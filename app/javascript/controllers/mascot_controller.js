import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["message", "body", "button"]
  static values = { phrases: Array }

  change() {
    const actual = this.messageTarget.textContent.trim()
    const otras = this.phrasesValue.filter((frase) => frase !== actual)
    this.messageTarget.textContent = otras[Math.floor(Math.random() * otras.length)]
  }

  toggle() {
    this.bodyTarget.classList.toggle("d-none")
    this.buttonTarget.classList.toggle("d-none")
  }
}
