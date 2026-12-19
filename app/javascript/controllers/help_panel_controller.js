import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["instructions", "instructionsButton", "chat", "chatButton", "error"]

  instructions() {
    this.showChat(false)
  }

  sendMessage(event) {
    if (event.key !== "Enter" || event.isComposing || event.shiftKey) return

    event.preventDefault()
    const { form, value } = event.currentTarget
    if (event.repeat || !value.trim() || form.hasAttribute("aria-busy")) return

    form.requestSubmit()
  }

  chat(event) {
    if (this.chatTarget.querySelector(".chat-messages")) event.preventDefault()
    this.showChat(true)
  }

  showChat(visible) {
    this.instructionsTarget.hidden = visible
    this.chatTarget.hidden = !visible
    this.instructionsButtonTarget.setAttribute("aria-pressed", !visible)
    this.chatButtonTarget.setAttribute("aria-pressed", visible)
    if (visible) this.loaded()
  }

  finish(event) {
    this.errorTarget.hidden = !event.detail.error
    if (event.detail.error && !this.chatTarget.querySelector(".chat-messages")) this.instructions()
  }

  loaded() {
    const messages = this.chatTarget.querySelector(".chat-messages")
    if (messages) messages.scrollTop = messages.scrollHeight
  }
}
