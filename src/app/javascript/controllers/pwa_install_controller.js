import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.promptEvent = null
    this.onPrompt = (event) => {
      event.preventDefault()
      this.promptEvent = event
      this.element.hidden = false
    }
    this.onInstalled = () => {
      this.promptEvent = null
      this.element.hidden = true
    }

    window.addEventListener("beforeinstallprompt", this.onPrompt)
    window.addEventListener("appinstalled", this.onInstalled)
  }

  disconnect() {
    window.removeEventListener("beforeinstallprompt", this.onPrompt)
    window.removeEventListener("appinstalled", this.onInstalled)
  }

  async install() {
    if (!this.promptEvent) return

    this.promptEvent.prompt()
    await this.promptEvent.userChoice
    this.promptEvent = null
    this.element.hidden = true
  }
}
