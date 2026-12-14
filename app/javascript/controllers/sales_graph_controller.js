import { Controller } from "@hotwired/stimulus"
import Chart from "chart.js/auto"

export default class extends Controller {
  connect() {
    const canvas = this.element

    new Chart(canvas, {
      type: "line",
      data: {
        labels: JSON.parse(canvas.dataset.labels),
        datasets: [{
          label: "売上金額（円）",
          data: JSON.parse(canvas.dataset.values),
          borderWidth: 2,
          tension: 0.3
        }]
      },
      options: {
        responsive: true,
        scales: {
          y: {
            beginAtZero: true
          }
        }
      }
    })
  }
}