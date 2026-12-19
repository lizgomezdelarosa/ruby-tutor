import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "host", "status", "button"]
  static values = { key: String, restore: Boolean, clear: Boolean }

  async connect() {
    try {
      if (this.clearValue) {
        localStorage.removeItem(this.keyValue)
        return
      }
      const draft = this.restoreValue ? localStorage.getItem(this.keyValue) : null
      if (draft !== null) {
        this.inputTarget.value = draft
        this.statusTarget.textContent = "Borrador recuperado"
      }
    } catch {
      if (this.clearValue) return
      this.statusTarget.textContent = "Guardado local no disponible"
    }

    const host = this.hostTarget
    try {
      const [{ basicSetup, EditorView }, { StreamLanguage, indentUnit }, { ruby }, { oneDark }] = await Promise.all([
        import("codemirror"),
        import("@codemirror/language"),
        import("@codemirror/legacy-modes/mode/ruby"),
        import("@codemirror/theme-one-dark")
      ])
      if (!host.isConnected || this.editor) return
      const input = this.inputTarget
      this.editor = new EditorView({
        parent: host,
        doc: input.value,
        extensions: [
          basicSetup, oneDark, StreamLanguage.define(ruby), indentUnit.of("  "),
          EditorView.lineWrapping,
          EditorView.contentAttributes.of({ "aria-label": "Escribe tu código Ruby" }),
          EditorView.updateListener.of(update => {
            if (!update.docChanged) return
            input.value = update.state.doc.toString()
            this.save()
          })
        ]
      })
      input.required = false
      input.hidden = true
    } catch (error) {
      console.warn("No se pudo iniciar el editor Ruby", error)
    }
  }

  save() {
    try {
      localStorage.setItem(this.keyValue, this.inputTarget.value)
      this.statusTarget.textContent = "Borrador guardado en este navegador"
    } catch {
      this.statusTarget.textContent = "No se pudo guardar el borrador"
    }
  }

  review(event) {
    if (!this.inputTarget.value.trim()) {
      event.preventDefault()
      this.statusTarget.textContent = "Escribe tu código antes de revisarlo."
      const field = this.editor || this.inputTarget
      field.focus()
      return
    }
    this.buttonTarget.disabled = true
    this.statusTarget.textContent = "Rubí está revisando tu código…"
  }

  reset(event) {
    if (this.hasButtonTarget) {
      this.buttonTarget.disabled = false
      this.statusTarget.textContent = event?.detail?.error ? "Error de conexión. Inténtalo de nuevo." : ""
    }
  }

  disconnect() {
    this.reset()
    if (!this.editor) return
    this.editor.destroy()
    this.editor = null
    this.inputTarget.hidden = false
    this.inputTarget.required = true
  }
}
