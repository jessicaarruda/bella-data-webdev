import "@hotwired/turbo-rails"
import "controllers"

if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("/service-worker").catch(() => {
      // Falha silenciosa garante melhoria progressiva (HU05, critério 3).
    })
  })
}
