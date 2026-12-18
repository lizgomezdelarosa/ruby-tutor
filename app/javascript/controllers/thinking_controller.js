import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button"]

  start() {
    this.buttonTarget.value = "Rubí está pensando…"
    this.buttonTarget.classList.add("disabled")
  }
}
