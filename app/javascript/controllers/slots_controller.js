import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="slots"
export default class extends Controller {
  static targets = ["slot", "rollButton"]
  static values = { gameId: Number }

  connect() {
    this.gameId = this.gameIdValue
    this.disabledCashOut = false
  }

  async roll(event) {
    // start spinning animation
    this.startSpinning()
    this.rollButtonTarget.disabled = true

    const resp = await fetch(`/games/${this.gameId}/rolls`, {
      method: "POST",
      headers: { "Accept": "application/json", "X-CSRF-Token": this.getMeta("csrf-token") },
      credentials: "same-origin"
    })

    const data = await resp.json()
    if (!resp.ok) {
      this.showMessage(data.error || "Roll failed")
      this.stopSpinningAndShow(['!','!','!'])
      this.rollButtonTarget.disabled = false
      return
    }

    // show results with a simple staggered stop (bonus: advanced animation)
    await this.showResultSequentially(data.result)

    // update game balance and bank balance
    document.getElementById("game-balance").textContent = data.game_balance
    const bank = document.getElementById("bank-balance")
    if (bank) bank.textContent = bank.textContent // bank doesn't change until cash out

    // enable/disable roll button dependent on balance
    if (data.game_balance < 1) {
      this.rollButtonTarget.disabled = true
    } else {
      this.rollButtonTarget.disabled = false
    }

    // set message
    if (data.winning) {
      this.showMessage(`You won ${data.reward} credits${data.cheated ? " (house re-rolled!)" : ""}`)
    } else {
      this.showMessage("No win this roll")
    }
  }

  startSpinning() {
    this.slotTargets.forEach(el => {
      el.textContent = '×'
      el.classList.add('animate-spin')
    })
  }

  stopSpinningAndShow(chars) {
    this.slotTargets.forEach((el, i) => {
      el.classList.remove('animate-spin')
      el.textContent = chars[i] || '—'
    })
  }

  async showResultSequentially(results) {
    // stop first after 500ms, second after another 500ms, third another 500ms
    for (let i = 0; i < this.slotTargets.length; i++) {
      await this.sleep(500)
      this.slotTargets[i].classList.remove('animate-spin')
      this.slotTargets[i].textContent = results[i]
    }
  }

  sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms))
  }

  showMessage(msg) {
    const el = document.getElementById("message")
    if (el) el.textContent = msg
  }

  getMeta(name) {
    const el = document.querySelector(`meta[name="${name}"]`)
    return el && el.content
  }

  // bonus: cash-out-cheat on hover: 40% chance to disable the button until next roll
  maybeDisableCashOut(event) {
    const shouldDisable = Math.random() < 0.4
    const btn = event.target
    if (shouldDisable) {
      btn.disabled = true
      this.disabledCashOut = true
      setTimeout(() => {
        // remain disabled until next roll; no automatic re-enable here
      }, 0)
    }
  }
}
