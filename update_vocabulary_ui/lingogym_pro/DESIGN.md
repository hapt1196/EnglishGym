# Design System Document

## 1. Overview & Creative North Star
This design system is built to transform the traditional "language learning" interface into a premium, editorial experience. We are moving away from the cluttered, gamified tropes of the industry toward a **Creative North Star** we call **"The Cognitive Sanctuary."**

The system prioritizes mental clarity and focus. It breaks the rigid, "boxed-in" feel of standard apps by utilizing intentional white space, high-contrast typographic scales, and a sophisticated layering technique that mimics physical stacks of high-end stationery. By treating every screen as an editorial layout rather than a functional grid, we create an environment that feels authoritative, modern, and high-fidelity.

## 2. Colors & Surface Philosophy
Our palette is rooted in a neutral foundation of soft greys and pure whites, allowing the vibrant primary skill colors to act as functional beacons.

### Color Tokens
*   **Background:** `#f9f9fe` (System Surface)
*   **Surface/Cards:** `#FFFFFF` (Surface Lowest)
*   **Speaking:** `#0058bc` (Primary)
*   **Listening:** `#006e28` (Secondary)
*   **Reading:** `#894d00` (Tertiary)
*   **Writing:** `#AF52DE` (System Purple)
*   **Grammar:** `#ba1a1a` (Error/Accent)
*   **Vocabulary:** `#FFCC00` (Accent)

### The "No-Line" Rule
To maintain a premium, high-end feel, **1px solid borders are strictly prohibited** for sectioning. Definition must be achieved through:
1.  **Background Shifts:** Placing a `surface-container-lowest` card on a `surface-container-low` background.
2.  **Tonal Transitions:** Using depth to suggest boundaries.
3.  **Vertical Rhythm:** Utilizing the Spacing Scale (8, 10, or 12 units) to create "invisible" borders through breathing room.

### Surface Hierarchy & Nesting
Treat the UI as a series of layered sheets.
*   **Level 0 (Base):** `surface` (`#f9f9fe`)
*   **Level 1 (Sections):** `surface-container-low` (`#f3f3f8`)
*   **Level 2 (Interactive Cards):** `surface-container-lowest` (`#ffffff`)
*   **Floating Elements:** Use Semi-transparent `surface` colors with a `backdrop-blur` of 20px to create a Glassmorphism effect for navigation bars and modal overlays.

## 3. Typography
We use **San Francisco (Inter as the web/token fallback)** to lean into the iOS 18+ native ecosystem. The typography scale is aggressive to establish a clear editorial hierarchy.

*   **Display (Display-LG/MD):** Used for "Success" states and major milestones. Heavy weight, tight tracking (-2%).
*   **Headlines (Headline-LG):** 2rem, Bold. Used for main screen titles (e.g., "Speaking"). This is the anchor of the page.
*   **Titles (Title-LG/MD):** 1.375rem to 1.125rem. Used for card headers. These should always be high-contrast against the body text.
*   **Body (Body-LG):** 1rem. High legibility, increased line height (1.5x) to ensure a comfortable reading experience during long learning sessions.
*   **Labels (Label-MD/SM):** 0.75rem. Always Uppercase or Medium weight to distinguish from body copy.

## 4. Elevation & Depth
Depth is a functional tool, not just a decorative one. We move away from heavy, "dirty" shadows in favor of **Tonal Layering.**

*   **The Layering Principle:** A `surface-container-lowest` card sitting on a `surface-container-high` background provides all the "lift" needed.
*   **Ambient Shadows:** For "Active" cards or floating CTAs, use an extra-diffused shadow: `offset: (0, 12), blur: 32, color: on-surface (6% opacity)`. This mimics natural light.
*   **The Ghost Border:** If a boundary is required for accessibility in dark mode or high-contrast scenarios, use the `outline-variant` token at **10% opacity**. It should be felt, not seen.
*   **Signature Glass:** Bottom navigation bars must use a Glassmorphism effect with a subtle `outline-variant` top stroke (10% opacity) to feel integrated with the content scrolling beneath them.

## 5. Components

### Interactive Elements
*   **Buttons:**
    *   *Primary:* Use the `primary` color (`#0058bc`) with a subtle gradient to `primary-container`. 24px corner radius (`xl`).
    *   *Secondary:* `surface-container-highest` background with `on-surface` text. No border.
*   **Progress Rings & Bars:** Use the specific Skill Color (e.g., Listening Green). Progress tracks should use `surface-container-high` to remain subtle.
*   **Cards:** 24px corner radius. Content should have a minimum of 20px (`5` on the spacing scale) internal padding to maintain the "Editorial" feel.

### Specialized Learning Components
*   **Skill Badges:** Small, circular containers using `primary-container` or `secondary-fixed` backgrounds with high-contrast icons (SF Symbols).
*   **Micro-Dictation Inputs:** Large, `surface-container-lowest` text areas with a "Ghost Border." Avoid the standard "input box" look; make it feel like a premium notebook page.
*   **Stat Clusters:** For the Dashboard, use intentional asymmetry. One large "Level" card paired with smaller, nested "Streak" cards to break the monotony of a standard grid.

## 6. Do's and Don'ts

### Do
*   **DO** use SF Symbols with a "Semibold" weight to match the heavy typography.
*   **DO** use `surface-container` shifts to separate "Skill Averages" on the dashboard instead of divider lines.
*   **DO** leave more white space than you think you need. The "Gym" should feel open and airy, not cramped.
*   **DO** use 24px (`xl`) corner radii for all main containers to emphasize the modern iOS 18 aesthetic.

### Don't
*   **DON'T** use black (`#000000`) for text. Use `on-surface` (`#1a1c1f`) to maintain a soft, high-end contrast.
*   **DON'T** use 1px dividers to separate list items. Use vertical spacing of 16px (`4`) or 20px (`5`).
*   **DON'T** use standard "Drop Shadows." If an element needs to pop, use a larger blur and a lower opacity tint.
*   **DON'T** align everything to a center axis. Use strong left-aligned headers and right-aligned metadata to create a dynamic, editorial flow.