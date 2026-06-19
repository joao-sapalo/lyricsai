import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]
  static debounce = 300

  connect() {
    this.timeout = null
  }

  search(event) {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.element.requestSubmit()
    }, this.debounce)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
