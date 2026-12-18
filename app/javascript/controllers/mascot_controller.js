import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["bubble", "body", "button"]
  static values = { phrases: Array }

  change() {
    const actual = this.bubbleTarget.textContent.trim()
    const otras = this.phrasesValue.filter((frase) => frase !== actual)
    this.bubbleTarget.textContent = otras[Math.floor(Math.random() * otras.length)]
  }

  toggle() {
    const oculta = this.bodyTarget.classList.toggle("d-none")
    this.buttonTarget.textContent = oculta ? "Mostrar a Ruby Tutor" : "Ocultar"
  }
}
