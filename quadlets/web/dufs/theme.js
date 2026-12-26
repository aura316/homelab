// Slop coded this script to preview images.
const IMAGES = /\.(jpe?g|jfif|png|webp|gif|avif|bmp|svg)$/i;
const list = document.querySelector(".paths-table tbody");

new MutationObserver(() => {
  for (const link of list.querySelectorAll(".cell-name a[target]")) {   // files only, not folders
    const icon = link.closest("tr").querySelector(".cell-icon svg");
    if (!icon || !IMAGES.test(link.textContent)) continue;
    const img = new Image();
    img.loading = "lazy";
    img.onerror = () => img.replaceWith(icon);
    img.src = link.href;
    icon.replaceWith(img);
  }
}).observe(list, { childList: true });
