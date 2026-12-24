# How Palms Down was tested

Only write down what really happened. No names: this repository is public. No outside testers so far, and nobody has used it on a real iPhone yet.

| Dates | How | What we found | What we changed |
|---|---|---|---|
| Dec 24, 2026 | Automated tests and a review of every screen on simulated iPhones, with an AI assistant | On an iPhone SE, words were hidden behind the buttons on five screens | The rings shrink on short iPhones |
| Dec 24, 2026 | Apple's body finder on drawn people, from 8 camera angles | It sometimes swaps the left and right hand, so 2 of 8 angles were counted wrong | Each hand is compared with the nearest resting place. All 8 angles now count 10 of 10 |
