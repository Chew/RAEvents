import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  pick(event) {
    event?.preventDefault()

    const rows = Array.from(document.querySelectorAll("table tbody tr"))
    if (rows.length === 0) return

    this.highlighted?.classList.remove("table-active")

    const row = rows[Math.floor(Math.random() * rows.length)]
    row.classList.add("table-active")
    row.scrollIntoView({ behavior: "smooth", block: "center" })
    this.highlighted = row
  }
}
