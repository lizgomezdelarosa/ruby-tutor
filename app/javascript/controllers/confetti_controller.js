import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { pieces: { type: Number, default: 120 } }

  connect() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const colors = ["#E0115F", "#CC342D", "#FFC93C", "#3CCF4E", "#4DA8FF", "#9B5DE5"]

    for (let i = 0; i < this.piecesValue; i++) {
      const piece = document.createElement("div")
      const size = 6 + Math.random() * 8

      piece.style.cssText = `
        position: fixed;
        top: -20px;
        left: ${Math.random() * 100}vw;
        width: ${size}px;
        height: ${size * 0.6}px;
        background: ${colors[i % colors.length]};
        z-index: 2000;
        pointer-events: none;
      `
      document.body.appendChild(piece)

      const animation = piece.animate(
        [
          { transform: "translate(0, 0) rotate(0deg)", opacity: 1 },
          {
            transform: `translate(${(Math.random() - 0.5) * 300}px, 105vh) rotate(${Math.random() * 1080}deg)`,
            opacity: 0.9
          }
        ],
        {
          duration: 2500 + Math.random() * 2000,
          delay: Math.random() * 800,
          easing: "cubic-bezier(0.2, 0.6, 0.4, 1)",
          fill: "forwards"
        }
      )

      animation.onfinish = () => piece.remove()
    }
  }
}
