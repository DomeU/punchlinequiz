# Punchline Quiz

A full-window quiz app in a single `index.html`. Solo mode works offline; phone-buzzer mode needs a brief internet connection once at the start (see below).

## Run it

Browsers block `fetch()` of local files when a page is opened via `file://`, so serve the folder with any static server, e.g.:

```powershell
python -m http.server 8000
# then open http://localhost:8000
```

```bash
npx serve .        # alternative
```

Opening `index.html` directly by double-click also works: the app then falls back to a few built-in demo questions, and you can load your own `.json` with the **Load a different .json file** button or by dragging & dropping it onto the window.

No server installation and no Node.js are needed on any device. A static host (GitHub Pages, Netlify, any webspace) or just `python -m http.server` is enough to deliver the page.

## How it works

1. **Setup screen** — type a team name and click *Add team*. Each team automatically gets a generated logo (emoji + initials on a coloured tile derived from the name). Hit the dice on a team card to re-roll its logo, trash to remove it. Add as many teams as you like.
2. **Start quiz** — questions are shown as large as the window allows (the text auto-sizes to fit). Click an answer (or press `1`-`9` / `A`-`Z`): green check for correct (with confetti and points for the playing team), red X for wrong, and the correct answer is highlighted.
3. **Scoring** — the scoreboard in the header shows every team's points. Click a team to let it answer, or enable *Rotate turns* so teams take turns automatically. *Enter* advances to the next question.
4. **Final screen** — ranking with medals, then play again or edit teams.

## Your own questions (`questions.json`)

```json
{
  "questions": [
    {
      "question": "Your question?",
      "answers": ["Answer A", "Answer B", "Answer C", "Answer D"],
      "correct": 0,
      "category": "Optional category",
      "points": 100,
      "explanation": "Optional: shown after answering."
    }
  ]
}
```

- `correct` is the **index** (0-based) of the correct answer. A plain array at the top level works too, as does naming the correct answer as text.
- Any number of answers per question (2, 3, 4, ...) — the grid adapts.
- `points` defaults to 100, `category`/`explanation` are optional.

## Question types (categories) 🎤❝

Set a question's type with `type` (or just use the matching `category`) — it only changes how many answers the question has and its styling:

| Type | How to mark it | Answers | Styling |
|---|---|---|---|
| Default | anything else / nothing | as written in `answers` | the normal colourful look |
| 🎤 Punchline | `"category": "Punchline"` or `"type": "punchline"` | **3** (extras are trimmed) | cool black & white, sharp corners, loud uppercase |
| ❝ Quotes | `"category": "Quotes"` or `"type": "quotes"` | **4** (extras are trimmed) | serious serif look on deep slate |

Birthday bonus works with every type: the birthday team privately sees all authored answers and adds one extra answer at the end. The authored correct answer stays correct — picking the birthday answer does not score as correct, it pays `bonusPoints` to the birthday team. To hit the usual totals, author one fewer answer than the playable total (e.g. a Punchline bonus question with 2 authored answers gets a 3rd from the birthday team; Quotes/default with 3 authored get a 4th). Only after they submit does everyone see the question with all answers. Just combine the flags, e.g. `"category": "Punchline", "birthdayBonus": true`.

## Answer timer ⏱

In phone mode each question has a countdown (default **30 seconds**), shown big on the phones and as a chip on the host screen. Set it on the setup screen or in the lobby before starting: change the seconds per question (5–300) or untick **Timer on** to disable it entirely — the setting syncs between both screens and is sent to the phones. The timer starts when the question goes live for everyone (for birthday-bonus questions, after the birthday answer arrives). When it runs out, the host automatically reveals the answer: teams that locked in score as usual, teams that didn't answer get no points for that question. If every team answers earlier, the round still reveals immediately.

## Birthday bonus questions 🎂

1. On the setup screen, mark one team as the **birthday child** with the 🎂 button on its team card (only one team at a time; the scoreboard and final ranking show 🎂 next to it).
2. In `questions.json` mark a question with a boolean attribute (aliases like `birthdayQuestion` / `birthday_child` also work):

```json
{
  "question": "What will the birthday child never give up?",
  "answers": ["That one hoodie", "Filthy socks"],
  "correct": 0,
  "birthday": true,
  "bonusPoints": 25
}
```

`bonusPoints` is the points **per vote** (default 25). Flow on a birthday question:

- **Phone mode:** the birthday team's phones get a text field — they add their own answer. Everyone else's phones then show that answer with a 👍 vote button (15 seconds, host can end early on the big screen). The big screen shows the question/answer live with a running vote counter. Every vote pays `bonusPoints` to the birthday team, then the normal buzz round for that question starts.
- **Solo mode:** the birthday child says the answer out loud, the host types it into the big-screen panel (the input is masked with dots, so the audience can't read it), and clicks **+1 vote** once per fan who votes for it, then **End voting & award points**.

With `"birthdayBonus": true` the flow is different: the big screen shows a **waiting screen** first. Only the birthday team's phones see the question plus the preset answers (3 presets for Quotes/default, 2 for Punchline — see Question types above); they type one extra answer. Only after they submit does everybody see the question with all answers (the last one = birthday answer) — the authored correct answer stays correct and scores the question points as usual, while every team that picks the birthday answer pays `bonusPoints` to the birthday team (including the birthday team itself if it picks its own answer; that pick itself does not score).

Questions without a marked birthday team simply play as normal.

## Phone-buzzer mode (same Wi-Fi, no server to install)

1. On the host computer/tablet, create your teams, choose **Phone buzzers** as the game mode, and click **Create lobby & show QR**. Keep this tab open for the whole game — it is the game master.
2. The QR code encodes the address this quiz is hosted on plus the room code (e.g. `http://192.168.1.10:8000/index.html#join/ABCD2345`) — the lobby shows that exact link in an editable **"Address this quiz is hosted on"** field, so you can correct it live (phones can't reach `localhost`; use this computer's network IP). One scan opens the quiz on the phone, ready to join. Players scan the QR code with their phone camera (same Wi-Fi) and tap **Join game** after entering a name and picking their team. The big screen lists who is connected; hit **Begin quiz** whenever you are ready — players can also join mid-game.
3. Each round, the **question and all answers are shown big on the main screen** (live). Every team must lock in **one answer per question** — any player/phone on that team can tap an answer, the first one from the team counts and locks it. The big screen shows a live **Teams answered** panel (✅ + player name, or ⏳ waiting) and the round only reveals automatically once every team with a connected phone has answered; the host can press **Reveal answer** at any time to reveal early. Every team that picked the correct answer scores the question points.
4. The QR button during the quiz re-shows the join code. After the last question the final ranking appears on the big screen and on the phones.

### How the connection works (briefly)

- At the start, each device briefly uses the internet: the PeerJS library is downloaded from a CDN, and PeerJS's free cloud broker introduces the phones to the host (it only exchanges the short "hello, please connect" signaling — peer IDs and IP addresses, no game content).
- The game itself then runs directly between the devices over WebRTC data channels on your local Wi-Fi — no server in between, and it keeps working if the internet drops after pairing.
- `file://` caveat: if you open `index.html` by double-click instead of serving it, the QR code can only contain the room code (a file path is useless on a phone). Copy the same `index.html` to each phone, open it there, choose *Phone buzzers*, and type in the room code manually. Serving the page over http(s) makes the QR a one-tap join link.
- The public broker sees connection metadata (peer IDs, IPs). Fine for a party quiz, not for secrets — the correct answer is never sent to phones before the reveal.

Opening `index.html` by double-click still gives you the solo mode with demo questions.
