import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["events"]

  apply() {
    const ids = Array.from(this.element.querySelectorAll(".menu-item.selected"), (item) => item.dataset.bsValue)
    this.eventsTarget.value = ids.join(",")
  }
}
