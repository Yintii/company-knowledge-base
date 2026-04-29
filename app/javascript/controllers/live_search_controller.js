import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]

  connect() {
    this._timer = null
  }

  search() {
    clearTimeout(this._timer)
    this._timer = setTimeout(() => {
      this.formTarget.requestSubmit()
    }, 300) // 300ms debounce — adjust to taste
  }

  disconnect() {
    clearTimeout(this._timer)
  }
}