# Load Scout: Next Load (Freshest1 LLC)

Live page: https://losgtz.github.io/freshest1-loads-7c44ad1a/

Static GitHub Pages site. `index.html` reads `loads.json` and draws the load cards. It re-checks `loads.json` every 5 minutes (and when the tab comes back into view). No build step.

## Files

- `index.html`: the page (filters, cards, Accept / Undo).
- `loads.json`: the data the page shows.
- `update-loads.sh`: replaces `loads.json` on the live site. A copy also sits at `/workspace/freshest1-loads/update-loads.sh`.

## Updating the loads (for Load Scout)

1. Write the new data to a file, e.g. `/workspace/freshest1-loads/new-loads.json`. Keep the same shape as `loads.json`.
2. Run:

   ```bash
   /workspace/freshest1-loads/update-loads.sh /workspace/freshest1-loads/new-loads.json
   ```

   It checks the JSON, looks up the current file sha, and commits with `gh api -X PUT repos/losgtz/freshest1-loads-7c44ad1a/contents/loads.json`. The live page usually updates within about a minute.

Direct equivalent without the script:

```bash
REPO=losgtz/freshest1-loads-7c44ad1a; FILE=new-loads.json
SHA=$(gh api "repos/$REPO/contents/loads.json?ref=main" --jq .sha)
gh api -X PUT "repos/$REPO/contents/loads.json" -f message="Update loads.json" -f branch=main \
  -f sha="$SHA" -f content="$(base64 -w0 "$FILE")"
```

## loads.json shape

```json
{
  "updated": "ISO 8601 time, shown as 'Updated ...' in Central time",
  "example": true,
  "carrier": {"name": "Freshest1 LLC", "contact": "Rodolfo Acosta", "mc": "MC-1792658", "usdot": "4523630"},
  "truck": {"equipment": "53 ft step deck with ramps", "max_lb": 43000, "twic": true},
  "search": {"from": "Houston, TX", "deadhead_mi": 150, "window": "pickup in the next 24 hrs"},
  "notify": {"email": "Carlos's address for Accept emails", "sms": ""},
  "loads": [
    {
      "id": "stable unique id",
      "origin": "", "destination": "", "pickup": "", "drop": "",
      "rate": 1250, "rate_per_mile": 4.98, "miles": 251, "weight_lb": 31000,
      "broker": "", "commodity": "", "deadhead_mi": 9, "load_type": "", "source": "",
      "tags": ["STEP DECK", "RAMPS: DRIVE-ON", "9 MI DH"]
    }
  ]
}
```

Rules for the data:

- `id`: required, stable and unique. Keep the same id for the same load across updates, so Rodolfo's Accepted list and the NEW badge stay right. Never reuse an old id for a different load.
- `example`: `true` shows the yellow EXAMPLE DATA banner. Set it to `false` for real loads.
- Missing or `null` fields show blank or are hidden. Don't fill in guesses.
- Numbers are formatted by the page (`1250` shows as `$1,250`). Strings are shown as written.
- Tags set the pill colors and the card's left stripe: `TWIC REQUIRED` is blue (stripe blue), `FLATBED LOAD: FITS STEP DECK` is orange (stripe orange), `STEP DECK` and `RAMPS: ...` are green, `BROKER CREDIT UNKNOWN` is yellow, `N MI DH` is gray. Anything else is gray.
- Put loads in best-match-first order. The page does not re-sort.
- `notify.sms`: optional phone number. When set, accepted cards show a "Text Carlos" link. Leave it `""` to hide that link.
- Don't put passwords, emails or phone numbers in the data other than `notify`.

## Filters

- **Step deck**: keeps loads tagged step deck, ramps, or flatbed-that-fits-step-deck.
- **TWIC**: keeps loads tagged TWIC.
- **Min rate / Min $/mile**: hides loads below the number, and loads with no value for it.

## Accept

Tapping **Accept** opens Rodolfo's email app with a message to `notify.email`, subject `ACCEPT: <origin> → <destination> <rate>`, and every card field in the body. He presses Send to tell Carlos. The card moves to the **Accepted** section with **Undo**.

The accepted list lives on Rodolfo's phone only (browser localStorage). If he uses another phone or browser, or clears site data, the list is empty there. A shared accepted queue that Carlos could see directly would need a small backend later.
