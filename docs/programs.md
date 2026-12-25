# The monthly programs

People who pay get a new 4-week program every month, in a real update of the app. Nothing is locked by date, and the app never lists what is coming.

- In the app: Legs First, there from day one, so nobody pays and finds nothing.
- Waiting in `next/programs.json`, already in all eleven languages: Hold Steady, Quick Feet, Floor Work, All Six, Long Days.

## Every month
1. `python3 tools/programs.py --add` moves the next one into the app and its translations into the catalog.
2. Raise the version in `project.yml`, name the new program in the "What's new" text, and run Check.
3. Submit the update.

- **Never let it run dry:** `python3 tools/programs.py` fails when fewer than two are waiting. Check runs it.
- Never change the ID of a released program: progress is saved under it.
- Never promise a health or fitness result in a name or description.
- Each needs four weeks of seven days, one to four sets a day, and paid moves on at least 15 days. The tests check this.
