import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["line", "container"]

  connect() {
    this.currentLine = 0
  }

  scrollToLine(event) {
    const index = this.lineTargets.indexOf(event.currentTarget)
    if (index >= 0) {
      this.currentLine = index
      this.highlightCurrentLine()
    }
  }

  highlightCurrentLine() {
    this.lineTargets.forEach((line, index) => {
      line.classList.toggle("text-[#1DB954]", index === this.currentLine)
      line.classList.toggle("text-white", index !== this.currentLine)
      line.classList.toggle("text-lg", index === this.currentLine)
      line.classList.toggle("font-bold", index === this.currentLine)
    })

    if (this.currentLine >= 0 && this.hasContainerTarget) {
      const currentEl = this.lineTargets[this.currentLine]
      currentEl?.scrollIntoView({ behavior: "smooth", block: "center" })
    }
  }

  nextLine() {
    if (this.currentLine < this.lineTargets.length - 1) {
      this.currentLine++
      this.highlightCurrentLine()
    }
  }

  prevLine() {
    if (this.currentLine > 0) {
      this.currentLine--
      this.highlightCurrentLine()
    }
  }
}
