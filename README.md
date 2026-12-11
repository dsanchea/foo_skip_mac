# foo_skip_mac

Native **Skip Track** component for foobar2000 on macOS (Apple Silicon + Intel).

Inspired by the classic Windows `foo_skip` by Case.

### Features

- Editable skip **query** in Preferences → Tools → Skip Track (Mac)
  - Default: `%play_count% GREATER 0`
  - Full foobar2000 search query syntax supported (`%play_count%`, `%rating%`, `%last_played% DURING LAST 8 HOURS`, etc.)
- Support for the **SKIP** tag (partial track skipping)
  - `SKIP=-0:01:25` → skip first 85 seconds
  - `SKIP=3:45-` → skip from 3:45 to the end
  - `SKIP=0:30-2:00` → skip the middle section
- Toggle to enable/disable full-track skipping
- Option “Skip even manually selected tracks”
- Safe `play_callback` implementation (no crashes on exceptions)

### Requirements

- foobar2000 v2.x for macOS
- macOS 12 Monterey or later
- Apple Silicon or Intel

### Installation (once you have the .fb2k-component)

1. Open foobar2000 → Preferences (⌘,) → Components
2. Click the **+** button
3. Select the downloaded `foo_skip_mac.fb2k-component`
4. Restart when asked

Then go to **Preferences → Tools → Skip Track (Mac)** and set your query.

---

## How to get the binary (.fb2k-component) – Cloud build with GitHub Actions

You only need a GitHub account (you already have one).

### Step-by-step

1. **Create a new repository** on GitHub
   - Name suggestion: `foo_skip_mac`
   - Public or Private (both work)
   - Do **not** initialize with README (we will push the code)

2. **Clone it locally** (or use GitHub Desktop / the web editor)

3. **Copy all the files** from this folder (`foo_skip_mac/`) into your new repository root.
   The structure must look like this:
   ```
   foo_skip_mac/
   ├── .github/
   │   └── workflows/
   │       └── build.yml
   ├── src/
   ├── Resources/
   ├── Scripts/
   ├── README.md
   └── ...
   ```

4. **Commit and push** everything to the `main` branch.

5. Go to the **Actions** tab of your repository.
   - The workflow “Build foo_skip_mac” will start automatically.
   - Wait until it finishes (usually 4–8 minutes).

6. When the workflow succeeds, go to the **Releases** section of the repository (or the Artifacts of the successful run).
   - Download `foo_skip_mac.fb2k-component`.

7. Install it in foobar2000 as described above.

### Notes about the build

- The workflow downloads the official foobar2000 SDK, builds the required static libraries, compiles the component for both arm64 and x86_64, and packages a universal `.fb2k-component`.
- If the workflow fails the first time, check the log. The most common issues are temporary SDK download problems; just re-run the workflow.

---

### Configuration after install

Preferences → Tools → Skip Track (Mac)

- **Enable skip** (checkbox)
- **Skip query** (text field) → put e.g. `%play_count% GREATER 0`
- **Skip manually selected tracks** (checkbox)
- The SKIP tag works automatically on any track that has it.

Enjoy!
