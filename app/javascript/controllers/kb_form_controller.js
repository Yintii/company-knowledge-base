// app/javascript/controllers/kb_form_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "article", "document" ]

  toggle(event) {
    this.articleTarget.classList.toggle("hidden")
    this.documentTarget.classList.toggle("hidden")
  }
}