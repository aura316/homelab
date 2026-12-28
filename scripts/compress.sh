#!/bin/env sh
# This is to be used with the systemd unit

set -e

OUTPUT_EXT=mp4
UPLOAD_DIR=${1:?This script takes the path from the systemd watcher}
FAILED_DIR=$UPLOAD_DIR/failed
OUTPUT_DIR=/file-server/public
PUBLIC_URL=https://public.auraden.xyz
NTFY_URL=http://localhost/uploads
# Encoding on h264 because thats what the GPU encodes
FFMPEG_FLAGS="-v error -xerror -vaapi_device /dev/dri/renderD128 -vf format=nv12,hwupload -c:v h264_vaapi -qp 38 -movflags +faststart"

rand_id() {
    tr -dc 'a-z0-9' < /dev/urandom | head -c 7
}

notify_success() {
    link="$PUBLIC_URL/$1"
    timeout 10 \
        podman exec ntfy ntfy publish --quiet \
        --title "New upload 🍑" \
        --actions="copy, Copy link, $link; \
                   view, Open, $link" \
        $NTFY_URL "$link" \
        || true
}

notify_failure() {
    timeout 10 \
        podman exec ntfy ntfy publish --quiet \
        --title "Upload failed 🍆" \
        $NTFY_URL \
        "$1 has been moved to the failure zone..." \
        || true
}
# Prints one file, or nothing when the folder is empty
get_file_to_upload() {
    find "$UPLOAD_DIR" -maxdepth 1 -type f ! -name '.*' -print -quit
}

# Every pass has to move or delete the file, otherwise this loops forever
while file=$(get_file_to_upload) && [ -n "$file" ]; do
    new_name=$OUTPUT_DIR/$(rand_id)
    file_ext=${file##*.}

    # This script triggers when the directory changes, meaning a file can be mid copy for it to trigger.
    # That leads to ffmpeg trying to open an unfinished file and breaking, so we wait 15 seconds before processing to try and avoid it.
    # This could lead to issues with mkv files because ffmpeg may not report errors on unfinished files there (due to them being chunked)
    sleep 10

    case "$file" in
        *.mp4 | *.mov | *.mkv | *.webm)
            new_file_name=$new_name.$OUTPUT_EXT
            if ffmpeg -i "$file" $FFMPEG_FLAGS "$new_file_name"; then
                # If compression was successful we can delete the old file
                rm "$file"
                notify_success "$(basename "$new_file_name")"
            else
                # If compression failed, move the file to a failure directory so it feels lonely and ashamed
                # Also clean up the file ffmpreg was creating
                mkdir -p "$FAILED_DIR"
                mv "$file" "$FAILED_DIR"
                rm -f "$new_file_name"
                notify_failure "$(basename "$file")"
            fi
            ;;
        *.*)
            # To avoid infinite loop, move non videos (with ext) to upload folder
            mv "$file" "$new_name.$file_ext"
            ;;
        *)
            # Extra case necessary for files with no extension otherwise it would break
            mv "$file" "$new_name"
            ;;
    esac
done
