import { expect, test } from "@playwright/test"

const pit = (page, player, number) => page.locator(`#player-${player}-pit-${number}`)
const board = page => page.locator("#game")
const moving = page => page.locator("#game[data-animating='true']")

async function start(page, reducedMotion = "no-preference") {
  await page.emulateMedia({ reducedMotion })
  await page.goto("/")
  await page.locator(".phx-connected").getByRole("button", { name: "Start a new game" }).click()
  await expect(board(page)).toHaveAttribute("data-move-version", "0")
}

async function enableMotion(page) {
  // Let the hook process the media change before triggering a move. Its change
  // listener cancels playback, so racing it can interrupt the next animation.
  await page.evaluate(() => {
    window.motionPreferenceChanged = new Promise(resolve => {
      matchMedia("(prefers-reduced-motion: reduce)").addEventListener("change", () => resolve(), { once: true })
    })
  })
  await page.emulateMedia({ reducedMotion: "no-preference" })
  await page.evaluate(() => window.motionPreferenceChanged)
}

// Record counts as each flight starts, without assuming animation timings.
async function recordFlights(page, wellIds, pausePhase = null) {
  await page.evaluate(({ ids, pausePhase }) => {
    const animate = Element.prototype.animate
    const snapshot = () => ids.map(id => {
      const well = document.getElementById(id)
      return [Number(well.querySelector("strong").textContent), well.querySelectorAll(".seed").length]
    })
    window.flights = []
    window.pausedFlights = []
    Element.prototype.animate = function (...args) {
      const animation = animate.apply(this, args)
      if (this.matches(".motion-seed")) {
        const phase = document.querySelector("[data-motion-phase]").dataset.motionPhase
        window.flights.push({ phase, wells: snapshot() })
        if (phase === pausePhase) {
          animation.pause()
          window.pausedFlights.push(animation)
        }
      }
      return animation
    }
  }, { ids: wellIds, pausePhase })
}

async function checkGroupedLanding(page, { transfers, store, before, landed, final }) {
  const well = page.locator(`#${store}`)
  await expect.poll(() => page.evaluate(() => window.pausedFlights.length)).toBe(transfers)
  await expect(well.locator("strong")).toHaveText(String(before))
  await page.evaluate(() => window.pausedFlights[0].finish())
  await expect(well.locator("strong"), "first landing while remaining flights are paused")
    .toHaveText(String(landed), { timeout: 1000 })
  await expect(well.locator(".seed")).toHaveCount(Math.min(landed, 6))
  await expect(moving(page).locator(".motion-seed")).toHaveCount(transfers - 1)
  await page.evaluate(() => window.pausedFlights.slice(1).forEach(flight => flight.finish()))
  await expect(moving(page)).toHaveCount(0)
  await expect(well.locator("strong")).toHaveText(String(final))
}

test("sown stones and counts appear at their destinations only after landing", async ({ page }) => {
  await start(page)
  await recordFlights(page, ["player-1-pit-1", "player-1-pit-2", "player-1-pit-3"])
  await pit(page, 1, 1).getByRole("button").click()
  await expect(board(page)).toHaveAttribute("data-move-version", "1")
  await expect(moving(page)).toHaveCount(0)

  const flights = await page.evaluate(() => window.flights)
  expect(flights.map(flight => flight.wells)).toEqual([
    [[0, 0], [4, 4], [4, 4]],
    [[0, 0], [5, 5], [4, 4]],
    [[0, 0], [5, 5], [5, 5]],
    [[0, 0], [5, 5], [5, 5]],
  ])
  await expect(pit(page, 2, 1).locator("strong")).toHaveText("4")
  await expect(pit(page, 1, 5).locator("strong")).toHaveText("5")
  await expect(pit(page, 1, 2).getByRole("button")).toHaveAccessibleName("Player 1 pit 2: 5 seeds")
})

test("captured stones are credited to the store only after their flights", async ({ page }) => {
  await start(page, "reduce")
  await pit(page, 1, 5).getByRole("button").click()
  await expect(board(page)).toHaveAttribute("data-move-version", "1")
  await pit(page, 2, 1).getByRole("button").click()
  await expect(board(page)).toHaveAttribute("data-move-version", "2")
  await enableMotion(page)
  await recordFlights(page, ["player-1-store", "player-1-pit-5", "player-2-pit-2"], "capture")
  await pit(page, 1, 1).getByRole("button").click()
  await expect(board(page)).toHaveAttribute("data-move-version", "3")
  await checkGroupedLanding(page, { transfers: 2, store: "player-1-store", before: 1, landed: 2, final: 8 })
  const flights = await page.evaluate(() => window.flights)
  expect(flights.filter(flight => flight.phase === "capture").map(flight => flight.wells))
    .toEqual([[[1, 1], [0, 0], [0, 0]], [[1, 1], [0, 0], [0, 0]]])
  await expect(page.locator("#player-1-store strong")).toHaveText("8")
})

test("an extra turn cannot be used until animation finishes", async ({ page }) => {
  await start(page)
  // Hold the first real flight so the click is guaranteed to occur during playback.
  await page.evaluate(() => {
    const animate = Element.prototype.animate
    Element.prototype.animate = function (...args) {
      const animation = animate.apply(this, args)
      if (this.matches(".motion-seed") && !window.heldFlight) {
        animation.pause()
        window.heldFlight = animation
      }
      return animation
    }
  })
  await pit(page, 1, 3).getByRole("button").click()
  await expect(moving(page)).toBeVisible()
  const nextPit = pit(page, 1, 1).getByRole("button")
  await nextPit.click()
  await page.evaluate(() => window.heldFlight.finish())
  await expect(moving(page)).toHaveCount(0)
  await expect(board(page)).toHaveAttribute("data-move-version", "1")
  await expect(pit(page, 1, 1).locator("strong")).toHaveText("4")
  await nextPit.click()
  await expect(board(page)).toHaveAttribute("data-move-version", "2")
})

test("reduced motion updates counts without creating flights and preserves move details", async ({ page }) => {
  await start(page, "reduce")
  await recordFlights(page, ["player-1-store"])
  await pit(page, 1, 3).getByRole("button").click()
  await expect(board(page)).toHaveAttribute("data-move-version", "1")
  await expect(page.locator("#player-1-store strong")).toHaveText("1")
  await expect(moving(page)).toHaveCount(0)
  expect(await page.evaluate(() => window.flights)).toEqual([])
  await page.getByText("Last move", { exact: true }).click()
  await expect(page.locator("#move-details li")).toContainText("Player 1 store")
})

test("the final move keeps its score when Enter repeats and allows a fresh restart", async ({ page }) => {
  await start(page, "reduce")
  const opening = [[1, 3], [1, 6], [2, 2], [2, 3], [1, 1], [2, 4], [1, 1], [2, 5], [1, 3]]
  for (const [index, [player, number]] of opening.entries()) {
    await pit(page, player, number).getByRole("button").click()
    await expect(board(page)).toHaveAttribute("data-move-version", String(index + 1))
  }
  await enableMotion(page)
  await recordFlights(page, ["player-1-store", "player-2-store"], "sweep")
  await pit(page, 2, 6).getByRole("button").focus()
  await page.keyboard.down("Enter")
  const replay = page.getByRole("button", { name: "Play again" })
  await expect(replay).toBeFocused()
  await checkGroupedLanding(page, { transfers: 5, store: "player-1-store", before: 8, landed: 10, final: 40 })
  // Keyboard.down sends a trusted repeated keydown when Enter is already held.
  const replayClicks = await replay.evaluateHandle(button => {
    const counter = { total: 0 }
    button.addEventListener("click", () => counter.total++)
    return counter
  })
  await page.keyboard.down("Enter")
  expect(await replayClicks.evaluate(counter => counter.total)).toBe(0)
  await expect(page.locator("#game-result")).toContainText("Player 1: 40")
  await page.keyboard.up("Enter")
  await page.keyboard.press("Enter")
  await expect(page.locator("#game-result")).toHaveCount(0)
  await expect(pit(page, 1, 1).locator("strong")).toHaveText("4")
})

test("the computer waits for the human's animation and plays its extra turn", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "no-preference" })
  await page.goto("/")
  await page.locator(".phx-connected #start-computer-game").click()
  await recordFlights(page, ["player-2-store"], "sow")
  await pit(page, 1, 1).getByRole("button").focus()
  await page.keyboard.press("Space")
  for (const [version, drops] of [[1, 4], [2, 4], [3, 5]]) {
    await expect(board(page)).toHaveAttribute("data-move-version", String(version))
    const offset = version === 1 ? 0 : version === 2 ? 4 : 8
    for (let i = 0; i < drops; i++) {
      await expect.poll(() => page.evaluate(() => window.pausedFlights.length)).toBe(offset + i + 1)
      await page.evaluate(index => window.pausedFlights[index].finish(), offset + i)
    }
  }
  await expect(moving(page)).toHaveCount(0)
  await expect(page.locator("#current-player")).toHaveText("Your turn")
  await expect(page.locator(".pit button:not(:disabled):focus")).toHaveCount(1)
  await expect(page.locator("#player-2-store strong")).toHaveText("2")
})

test("the computer takes its turns with reduced motion", async ({ page }) => {
  await page.emulateMedia({ reducedMotion: "reduce" })
  await page.goto("/")
  await page.locator(".phx-connected #start-computer-game").click()
  await recordFlights(page, ["player-2-store"])
  await pit(page, 1, 1).getByRole("button").click()
  await expect(board(page)).toHaveAttribute("data-move-version", "3")
  await expect(page.locator("#current-player")).toHaveText("Your turn")
  expect(await page.evaluate(() => window.flights)).toEqual([])
})
