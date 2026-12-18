const reducedMotion = () => window.matchMedia("(prefers-reduced-motion: reduce)")

// Reverse the transfers to recover the pre-move counts from the server's final board.
function countsBeforeMove(finalCounts, trace) {
  const counts = new Map(finalCounts)
  const undo = ({from, to, count}) => {
    counts.set(to, counts.get(to) - count)
    counts.set(from, counts.get(from) + count)
  }
  for (const step of [...trace].reverse()) {
    if (step.kind === "sow") {
      for (const drop of step.drops) undo({...drop, from: step.from})
    } else {
      for (const transfer of step.transfers) undo(transfer)
    }
  }
  return counts
}

// The server owns the game; only the displayed counts follow the animation.
export const BoardMotion = {
  mounted() {
    this.version = this.el.dataset.moveVersion
    this.layer = this.el.querySelector(".motion-layer")
    this.prefix = this.el.id.slice(0, -"game".length)
    this.preference = reducedMotion()
    this.abort = () => this.playback?.abort()
    this.onClick = event => {
      const button = event.target.closest("button")
      if (!button) return

      if (this.playback && button.matches(".pit-content, [data-motion-preview], [phx-click='play-again']")) {
        event.preventDefault()
        event.stopImmediatePropagation()
      } else if (button.matches("[data-motion-preview]")) {
        this.el.querySelector(".move-details").open = true
        this.play()
      }
    }
    this.onKeydown = event => {
      if (event.repeat && ["Enter", " "].includes(event.key) &&
          event.target.matches(".pit-content, button[phx-click='play-again']")) {
        event.preventDefault()
      }
    }
    this.el.addEventListener("click", this.onClick, true)
    this.el.addEventListener("keydown", this.onKeydown, true)
    this.preference.addEventListener("change", this.abort)
    window.addEventListener("resize", this.abort)
    document.addEventListener("visibilitychange", this.abort)
    this.continueComputerTurn(this.version)
  },

  beforeUpdate() {
    this.focusedPit = this.el.querySelector(".pit-content:focus")
    this.focusedTurn = this.el.querySelector("[role='status'][tabindex='-1']:focus")
  },

  updated() {
    const version = this.el.dataset.moveVersion
    if (version === this.version) {
      if (this.displayCounts) this.paintCounts(this.displayCounts)
      return
    }

    this.version = version
    this.abort()
    if (this.focusedPit && (!this.focusedPit.isConnected || this.focusedPit.disabled)) {
      const target = this.nextControl() || this.el.querySelector("[role='status'][tabindex='-1']")
      target?.focus({preventScroll: true})
    } else if (this.focusedTurn && !this.focusedTurn.isConnected) {
      this.nextControl()?.focus({preventScroll: true})
    }
    this.focusedPit = null
    this.focusedTurn = null
    if (this.el.dataset.interactive === "true") this.playMove(version)
  },

  async playMove(version) {
    await this.play()
    if (version !== this.version || !this.el.isConnected) return
    this.continueComputerTurn(version)
    if (this.el.dataset.computerTurn === "false" && this.el.contains(document.activeElement) &&
        document.activeElement.matches("[role='status'][tabindex='-1']")) {
      this.nextControl()?.focus({preventScroll: true})
    }
  },

  nextControl() {
    return this.el.querySelector("button.pit-content:not(:disabled), [phx-click='play-again']")
  },

  continueComputerTurn(version) {
    if (!this.playback && this.el.dataset.computerTurn === "true") {
      this.pushEvent("move-played", {version})
    }
  },

  disconnected() { this.abort() },
  reconnected() { this.continueComputerTurn(this.version) },

  destroyed() {
    this.abort()
    this.el.removeEventListener("click", this.onClick, true)
    this.el.removeEventListener("keydown", this.onKeydown, true)
    this.preference.removeEventListener("change", this.abort)
    window.removeEventListener("resize", this.abort)
    document.removeEventListener("visibilitychange", this.abort)
  },

  well(id) {
    return this.el.querySelector(`#${CSS.escape(this.prefix + id)}`)
  },

  paintCounts(counts) {
    for (const [id, count] of counts) this.paintCount(id, count)
  },

  paintCount(id, count) {
    const well = this.well(id)
    const label = well.querySelector("strong")
    if (label.textContent !== String(count)) label.textContent = count
    const name = well.getAttribute("aria-label").replace(/\d+ seeds$/, `${count} seeds`)
    well.setAttribute("aria-label", name)
    well.querySelector("button.pit-content")?.setAttribute("aria-label", name)
    const pile = well.querySelector(".seed-pile")
    const limit = Number(pile.dataset.visibleLimit)
    const visible = Math.min(count, limit)
    pile.classList.toggle("seed-pile--heaped", count > limit)
    while (pile.childElementCount > visible) pile.lastElementChild.remove()
    while (pile.childElementCount < visible) {
      const seed = document.createElement("span")
      seed.className = "seed"
      pile.append(seed)
    }
  },

  async play() {
    if (this.preference.matches || this.el.dataset.motion === "reduced" || !Element.prototype.animate) return
    const trace = JSON.parse(this.el.dataset.moveTrace)
    if (!trace.length) return

    const controller = new AbortController()
    const finalCounts = new Map([...this.el.querySelectorAll(".pit, .store")].map(well => [
      well.id.slice(this.prefix.length), Number(well.querySelector(".seed-pile").dataset.count),
    ]))
    const counts = countsBeforeMove(finalCounts, trace)
    this.playback = controller
    this.displayCounts = counts
    this.el.dataset.animating = "true"
    // Hidden or suspended tabs may stop advancing the animation clock.
    const watchdog = setTimeout(() => controller.abort(), 4000)
    const change = (id, delta) => {
      counts.set(id, counts.get(id) + delta)
      this.paintCount(id, counts.get(id))
    }
    try {
      this.paintCounts(counts)
      for (const step of trace) {
        if (controller.signal.aborted) break
        this.el.dataset.motionPhase = step.kind
        if (step.kind === "sow") {
          let from = step.from
          change(from, -step.drops.length)
          // Bound long moves without omitting any destinations.
          const duration = Math.min(140, Math.max(50, 1800 / step.drops.length))
          for (const drop of step.drops) {
            if (controller.signal.aborted) break
            await this.fly({...drop, from}, duration, controller.signal)
            if (controller.signal.aborted) break
            change(drop.to, drop.count)
            from = drop.to
          }
        } else {
          for (const {from, count} of step.transfers) change(from, -count)
          await Promise.all(step.transfers.map(async transfer => {
            await this.fly(transfer, 450, controller.signal)
            if (!controller.signal.aborted) change(transfer.to, transfer.count)
          }))
        }
      }
    } finally {
      clearTimeout(watchdog)
      if (this.playback === controller) {
        this.paintCounts(finalCounts)
        this.displayCounts = null
        this.playback = null
        delete this.el.dataset.animating
        delete this.el.dataset.motionPhase
      }
    }
  },

  async fly({from, to, count}, duration, signal) {
    if (signal.aborted) return
    const center = id => {
      const well = this.well(id)?.querySelector(":is(.pit-content, .store-well)")
      if (!well) return null
      const {x, y, width, height} = well.getBoundingClientRect()
      return {x: x + width / 2, y: y + height / 2}
    }
    const a = center(from), b = center(to)
    if (!a || !b) return
    const origin = this.layer.getBoundingClientRect()
    const token = document.createElement("span")
    token.className = count === 1 ? "motion-seed" : "motion-seed motion-seed--group"
    if (count > 1) token.textContent = `×${count}`
    this.layer.append(token)
    const point = (x, y) => ({transform: `translate(${x - origin.x}px, ${y - origin.y}px) translate(-50%, -50%)`})
    const lift = Math.min(32, Math.hypot(b.x - a.x, b.y - a.y) / 5)
    const animation = token.animate([
      point(a.x, a.y),
      point((a.x + b.x) / 2, (a.y + b.y) / 2 - lift),
      point(b.x, b.y),
    ], {duration, easing: "ease-in-out", fill: "both"})
    const cancel = () => animation.cancel()
    signal.addEventListener("abort", cancel, {once: true})
    try {
      await animation.finished
    } catch (error) {
      if (!signal.aborted) throw error
    } finally {
      signal.removeEventListener("abort", cancel)
      token.remove()
    }
  },
}
