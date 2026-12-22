import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "waterButton", "fertilizeButton", "pestButton", "careLink"]
  static values = { needsWatering: Number, needsFertilization: Number, needsPest: Number }

  connect() {
    this.update()
  }

  update() {
    const selected = this.checkboxTargets.filter((checkbox) => checkbox.checked).length

    this.updateButton(this.waterButtonTarget, "💧 Regar", selected, this.needsWateringValue)
    this.updateButton(this.fertilizeButtonTarget, "🧪 Fertilizar", selected, this.needsFertilizationValue)
    this.updateButton(this.pestButtonTarget, "🐛 Pragas", selected, this.needsPestValue)
  }

  openCare(event) {
    event.preventDefault()

    const url = new URL(event.params.url, window.location.origin)
    this.checkboxTargets
      .filter((checkbox) => checkbox.checked)
      .forEach((checkbox) => url.searchParams.append("plant_ids[]", checkbox.value))

    this.careLinkTarget.href = url.toString()
    this.careLinkTarget.click()
  }

  updateButton(button, label, selected, needing) {
    const count = selected > 0 ? selected : needing
    button.textContent = `${label} (${count})`
  }
}
