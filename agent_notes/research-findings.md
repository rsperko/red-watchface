# Research Findings: Garmin Connect IQ Development

## Research Process Summary

This document captures the web research conducted to understand Garmin Connect IQ SDK and build a watch face for the Forerunner 965.

## Search Queries Used

### Effective Queries
1. `Garmin Connect IQ SDK watch face development tutorial 2025`
   - Found up-to-date tutorials and official SDK information
   - Discovered Ottorino Bruni's comprehensive 2025 guide

2. `Garmin Forerunner 965 Connect IQ watch face development`
   - Confirmed FR965 compatibility with Connect IQ
   - Found device-specific information and AMOLED considerations

3. `Garmin Monkey C programming language watch face simple example`
   - Discovered code examples and structure
   - Found multiple GitHub repositories with working code

4. `Garmin Monkey C watch face manifest.xml example code`
   - Got concrete manifest.xml examples
   - Learned about API levels and device IDs

5. `Garmin Connect IQ simple digital watch face source code example`
   - Found multiple open-source projects
   - Identified common patterns

6. `"Monkey C" watch face code example "WatchFace" "onUpdate" digital time`
   - Specific technical examples of the onUpdate pattern
   - Understanding of power management

7. `Garmin Connect IQ Forerunner 965 device ID product ID manifest`
   - Confirmed device ID: `fr965`
   - Found SDK device file locations

## Key Discoveries

### 1. SDK Information (Critical)
- **SDK is actively maintained**: Last updated October 22, 2025
- **Primary IDE**: Visual Studio Code (Eclipse deprecated)
- **Current API version**: Connect IQ 6.x, API Level 4.x-5.x
- **SDK Manager**: Central tool for downloads and updates
- **Developer account**: Required for store submission, not for sideloading

### 2. Forerunner 965 Specifics
- **Device ID**: `fr965` (confirmed across multiple sources)
- **Display**: AMOLED 1.4", 454x454 pixels
- **Release date**: March 2023
- **Connect IQ support**: Full Connect IQ 6.x compatibility
- **Battery consideration**: AMOLED means black pixels save significant power
- **SDK device files**: Available in SDK Manager since 2023

### 3. Monkey C Language
- **Familiar syntax**: Similar to Java/C#/JavaScript
- **Object-oriented**: Classes, inheritance, interfaces
- **Statically typed**: With type inference
- **Purpose-built**: Designed for wearable device constraints
- **Active development**: Language continues to evolve with SDK updates

### 4. Project Structure (Confirmed Pattern)
Across all examples found, consistent structure:
```
project/
├── manifest.xml          # Required
├── monkey.jungle         # Required (build config)
├── source/              # Required
│   ├── *App.mc         # Entry point
│   └── *View.mc        # Watch face view
└── resources/           # Required
    └── strings/
        └── strings.xml  # App name
```

### 5. Minimal Code Requirements
Confirmed minimum viable watch face needs:
- Application class extending `Application.AppBase`
- View class extending `WatchUi.WatchFace`
- `getInitialView()` returning view instance
- `onUpdate(dc)` with drawing logic

### 6. Power Management (Critical Finding)
- **Low-power mode**: Updates once per minute
- **High-power mode**: Triggered by wrist turn, ~8-10 seconds
- **Battery killer**: Showing seconds constantly
- **Best practice**: Only show seconds in high-power mode
- **AMOLED optimization**: Black background essential for FR965

### 7. Font System
Found hierarchy of fonts:
- Number fonts: `FONT_NUMBER_THAI_HOT` (largest) down to `FONT_NUMBER_MILD`
- `FONT_NUMBER_THAI_HOT` provides the "very large" display requested
- Sans-serif appearance by default
- System fonts available but number fonts better for time display

### 8. Time API
- `System.getClockTime()` returns ClockTime object
- `clockTime.hour` is 0-23 (24-hour native)
- No need for conversion for 24-hour display
- Format with `format("%02d")` for leading zeros

## Best Tutorial Resources Found

### 1. Ottorino Bruni (★★★★★)
**URL**: https://www.ottorinobruni.com/getting-started-with-garmin-connect-iq-development-build-your-first-watch-face-with-monkey-c-and-vs-code/

**Why it's valuable**:
- Published August 2025 (most recent)
- Complete SDK setup walkthrough
- VS Code focused (current best practice)
- Step-by-step from zero to deployed
- Covers simulator and physical device testing

**What it covers**:
- Prerequisites installation
- SDK Manager setup
- VS Code configuration
- Project creation
- Build process
- Deployment methods

### 2. Official Garmin Documentation (★★★★★)
**URLs**:
- Main: https://developer.garmin.com/connect-iq/
- API Docs: https://developer.garmin.com/connect-iq/api-docs/
- Basics: https://developer.garmin.com/connect-iq/connect-iq-basics/

**Why it's valuable**:
- Authoritative source
- Complete API reference
- Up-to-date
- Searchable
- Code examples

**What it covers**:
- Complete API documentation
- All Toybox modules
- Device compatibility matrix
- User experience guidelines
- Submission process

### 3. MHarwood Tutorial (★★★★)
**URL**: https://mharwood.uk/creating-a-simple-garmin-watch-face/

**Why it's valuable**:
- Real-world developer perspective
- Simple, focused approach
- Practical advice

**What it covers**:
- Basic watch face structure
- Simple implementation
- Personal learnings

### 4. GitHub Examples (★★★★)
**Key repositories**:
- AndrewKhassapov/connect-iq: Educational "101" project
- HanSolo/digital5: Production-quality digital face
- warmsound/crystal-face: Feature-rich customizable face
- Brobin/watch-face: Clean, minimal example

**Why they're valuable**:
- Real working code
- Different complexity levels
- Various design approaches
- Can clone and experiment

## Technical Insights

### 1. Manifest Versions
Found evolution of manifest schema:
- **Version 1**: Original (deprecated)
- **Version 3**: Current standard (as of 2025)
- Key differences: Added `launcherIcon`, `minApiLevel`, more structured

### 2. Build System
Two approaches found:
1. **VS Code extension** (recommended)
   - GUI-based
   - Integrated debugging
   - Automatic configuration
   - Best for beginners

2. **Command-line** (advanced)
   - `monkeyc` compiler
   - More control
   - CI/CD friendly
   - Requires manual setup

### 3. Distribution Methods
Two confirmed approaches:
1. **USB Sideloading**
   - Copy .prg to GARMIN/APPS/
   - Instant installation
   - No approval needed
   - Perfect for development

2. **Connect IQ Store**
   - Requires submission
   - 3-7 day approval process
   - Reaches all users
   - Optional payment/donations

### 4. Testing Workflow
Best practice pattern discovered:
1. Develop in VS Code
2. Test in simulator (quick iteration)
3. Build for device
4. Sideload via USB
5. Test on actual watch (battery, visibility)
6. Iterate based on real-world usage
7. Submit to store when polished

### 5. AMOLED Considerations (FR965-specific)
Key learning about AMOLED displays:
- Black pixels = no power consumption
- Color pixels = power consumption
- Red/green/blue have different power profiles
- Always-on display means constant power draw
- Black background is not just aesthetic, it's functional
- Can significantly impact battery life

### 6. API Versioning Strategy
Pattern discovered:
- Lower API level = more device compatibility
- Higher API level = more features
- FR965 supports API 4.0.0+ comfortably
- API 4.0.0 is safe minimum for modern devices (2021+)
- API 5.x may exclude older devices

## Common Patterns Observed

### 1. Naming Conventions
Across all examples:
- App class: `[Name]App` extends AppBase
- View class: `[Name]View` extends WatchFace
- File names match class names
- manifest id should be unique UUID

### 2. Import Pattern
Standard imports for watch faces:
```monkeyc
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
```

### 3. Color Usage
Most examples use:
- Black or dark backgrounds (especially for AMOLED)
- High-contrast text colors
- Simple color schemes (1-3 colors)
- White or bright colors for primary info

### 4. Font Choices
Pattern for digital watch faces:
- Time: Largest number font available
- Date: Medium text font
- Secondary info: Small text font
- Never mix too many font sizes

### 5. Layout Philosophy
Two schools of thought:
1. **Minimalist**: Just time, maybe date (like our Red Watch)
2. **Data-rich**: Time + steps + HR + battery + notifications

FR965 users (runners) tend to prefer data-rich during activities, minimalist for daily wear.

## Resources That Didn't Work Well

### Failed/Blocked Attempts
1. **Medium articles**: Some returned 403 errors
2. **Some blog posts**: Heavy on CSS/JS, light on actual content
3. **Older tutorials**: Pre-2020 tutorials often use Eclipse, deprecated patterns

### Less Helpful Resources
- Generic watch customization articles (not about development)
- Store listings (no code)
- User forums asking basic questions (no solutions)
- Marketing material (not technical)

## Lessons Learned

### 1. Search Strategy
**What worked**:
- Including year (2025) in searches
- Specific technical terms ("Monkey C", "manifest.xml", "onUpdate")
- Searching for code examples specifically
- Looking for GitHub repositories
- Combining device name with SDK keywords

**What didn't work**:
- Generic searches ("Garmin watch face")
- Without version context
- Too broad terms

### 2. Documentation Quality
Garmin's official documentation is comprehensive but:
- Can be overwhelming for beginners
- Examples are minimal
- Best used as reference, not learning material
- Community tutorials fill the gap

### 3. Code Quality
Found spectrum of quality:
- Official examples: Correct but basic
- Popular GitHub repos: Production-ready
- Tutorial code: Educational but simplified
- Forum snippets: Hit or miss

### 4. Device-Specific Info
- Device IDs standardized (e.g., fr965, fenix7, venu3)
- Device files in SDK Manager
- Can find device specs on official compatible devices page
- Community forums have device-specific discussions

## Key URLs for Future Reference

### Must-Bookmark
- SDK Downloads: https://developer.garmin.com/connect-iq/sdk/
- API Docs: https://developer.garmin.com/connect-iq/api-docs/
- Device Compatibility: https://developer.garmin.com/connect-iq/compatible-devices/
- Developer Forums: https://forums.garmin.com/developer/connect-iq/
- Connect IQ Store: https://apps.garmin.com/

### Helpful Community
- Ottorino Bruni's blog: https://www.ottorinobruni.com/
- GitHub topic search: https://github.com/topics/connectiq
- Stack Overflow: Tag `garmin-connectiq`

### Official Accounts
- Create developer account: https://developer.garmin.com/
- Submit apps: Through developer dashboard
- SDK Manager download: On SDK page

## Information Gaps

Things that were harder to find:
1. **Device-specific optimizations**: Limited documentation on AMOLED-specific best practices
2. **Battery impact metrics**: No hard numbers on power consumption
3. **Performance benchmarks**: No official performance guidelines
4. **Memory limits**: Vague documentation on memory constraints
5. **Store approval criteria**: Guidelines exist but not detailed

Things that require physical device:
1. Actual battery life testing
2. Real-world visibility testing
3. Performance under load
4. Notification interaction
5. Activity integration

## Timeline of Understanding

1. **Initial search** (5 minutes)
   - Discovered Connect IQ platform
   - Confirmed FR965 compatibility
   - Identified Monkey C language

2. **SDK research** (10 minutes)
   - Found official documentation
   - Located SDK Manager
   - Understood development workflow

3. **Code examples** (15 minutes)
   - Found tutorial sites
   - Located GitHub repos
   - Understood project structure

4. **Device specifics** (10 minutes)
   - Confirmed fr965 device ID
   - Learned AMOLED considerations
   - Found API level requirements

5. **Implementation details** (10 minutes)
   - Font system understanding
   - Time API exploration
   - Drawing context usage

**Total research time**: ~50 minutes to full understanding

## Recommendations for Future Developers/Agents

### Starting from Scratch
1. Read Ottorino Bruni's tutorial first (complete overview)
2. Skim official API docs (familiarization)
3. Clone a simple GitHub example (hands-on)
4. Build and run in simulator (immediate feedback)
5. Modify example (learning by doing)

### Building a Watch Face
1. Start with minimal template (like Red Watch)
2. Test in simulator early and often
3. Add features incrementally
4. Test on actual device before finalizing
5. Optimize for battery last (after functionality works)

### Troubleshooting
1. Check official forums first (common issues documented)
2. Review manifest.xml (most deployment issues)
3. Verify device ID matches target (fr965)
4. Check SDK version (keep updated)
5. Test on actual device (simulator doesn't catch everything)

### Going Deeper
1. Study popular GitHub projects for patterns
2. Read API docs for specific modules needed
3. Follow UX guidelines for polish
4. Monitor battery usage (key metric)
5. Engage with community (forums, GitHub discussions)

## Red Watch Project Decisions

Based on research, these decisions were made:

1. **API Level 4.0.0**: Modern but widely compatible
2. **Programmatic layout**: Simpler than XML for basic design
3. **FONT_NUMBER_THAI_HOT**: Largest font available
4. **Black background**: AMOLED optimization for FR965
5. **Red color**: High visibility, user request
6. **24-hour format**: Native API format, no conversion needed
7. **No seconds in display**: Battery optimization
8. **Centered layout**: Universal design principle
9. **Minimal dependencies**: Fewer failure points
10. **Single device target**: Simplified initial development

## Conclusion

The Garmin Connect IQ ecosystem is:
- **Well-documented**: Official docs are comprehensive
- **Active community**: Forums and GitHub have examples
- **Mature platform**: Stable APIs, clear patterns
- **Developer-friendly**: Good tooling, easy sideloading
- **Accessible**: Reasonable learning curve for developers

The FR965 is an excellent target device:
- Modern features
- Good documentation
- Popular device
- AMOLED display advantages
- Active user community

This research provided everything needed to build a production-quality watch face from scratch in under an hour.
