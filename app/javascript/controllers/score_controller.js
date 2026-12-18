import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["number", "bar"]
  static values = { score: Number, max: { type: Number, default: 10 } }

  connect() {
    setTimeout(() => {
      this.barTarget.style.width = `${(this.scoreValue / this.maxValue) * 100}%`
    }, 100)

    let actual = 0
    const timer = setInterval(() => {
      this.numberTarget.textContent = actual
      if (actual >= this.scoreValue) clearInterval(timer)
      actual += 1
    }, 120)
  }
}
