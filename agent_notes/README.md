# Agent Notes: Garmin Connect IQ Development

## Purpose

This directory contains comprehensive knowledge gathered during the development of the Red Watch face for the Garmin Forerunner 965. These notes are designed to bootstrap any future developer or LLM agent working on Garmin Connect IQ projects.

## Contents

### 1. [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md)
**Comprehensive technical knowledge base**

Contains:
- Complete overview of Connect IQ platform
- Monkey C language reference and syntax
- Project structure and architecture patterns
- Graphics system and drawing APIs
- Time/date handling
- Device information and specifications
- Build system and tooling
- Distribution methods
- Best practices and performance tips
- Common pitfalls and gotchas
- Testing strategies
- API version history

**Use this when**: You need deep technical understanding of any aspect of Connect IQ development.

**Key sections**:
- Monkey C Language
- Watch Face Architecture
- Graphics System
- Time and Date
- Forerunner 965 Specifications
- Build System
- Distribution

### 2. [development-patterns.md](development-patterns.md)
**Practical code patterns and recipes**

Contains:
- Quick-start templates
- Layout patterns (programmatic vs XML)
- Text centering techniques
- Color and style patterns
- Time formatting recipes
- Device info access patterns
- Performance optimization techniques
- Error handling approaches
- Multi-device support patterns
- Debugging strategies
- Testing checklists
- Optimization checklists

**Use this when**: You need copy-paste code examples or want to see how to implement specific features.

**Key sections**:
- Watch Face Development Workflow
- Quick Start Template
- Layout Patterns
- Time Formatting Patterns
- Performance Patterns
- Testing Checklist

### 3. [research-findings.md](research-findings.md)
**Documentation of the research process**

Contains:
- Search queries that worked (and didn't work)
- Key discoveries from web research
- Best tutorial resources with ratings
- Technical insights learned
- Common patterns observed across examples
- Resources that didn't work well
- Lessons learned about finding information
- Timeline of understanding
- Recommendations for future researchers

**Use this when**: You need to understand how this knowledge was gathered or want to do additional research.

**Key sections**:
- Search Queries Used
- Key Discoveries
- Best Tutorial Resources Found
- Technical Insights
- Lessons Learned
- Key URLs for Future Reference

### 4. [quick-reference.md](quick-reference.md)
**Fast lookup reference guide**

Contains:
- 30-second overview
- Essential links
- Prerequisites checklist
- Minimal watch face template (copy-paste ready)
- Build & deploy commands
- Common code snippets
- Font reference
- Color constants
- Device IDs
- Troubleshooting table
- FR965 specifications
- One-liner code snippets

**Use this when**: You need quick answers or code snippets without reading lengthy documentation.

**Key sections**:
- Minimal Watch Face (Copy-Paste Ready)
- Common Code Snippets
- Build & Deploy Commands
- Troubleshooting
- Quick Reference Tables

### 5. [vector-fonts-scaling.md](vector-fonts-scaling.md)
**Vector fonts and scaling deep dive**

Contains:
- Vector font discovery and availability on FR965
- Complete list of available vector fonts (RobotoCondensed, BionicBold, etc.)
- Using Graphics.getVectorFont() with VectorFontOptions
- Font sizing (pixels, ranges, behavior)
- Character spacing control (manual rendering technique)
- Performance considerations and optimization
- Known issues and limitations
- Real-world implementation examples
- Testing strategies
- Bitmap vs vector font comparison

**Use this when**: You need to create very large fonts, scale fonts to custom sizes, or control character spacing.

**Key sections**:
- Available Vector Fonts on FR965
- Using Vector Fonts
- Font Sizing
- Character Spacing Control
- Performance Considerations
- Best Practices
- Real-World Example: Red Watch

### 6. [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md)
**Power modes and sleep behavior deep dive**

Contains:
- High power vs low power mode fundamentals
- Lifecycle callbacks (onEnterSleep, onExitSleep)
- Implementation patterns for power mode detection
- AMOLED display burn-in protection requirements
- Testing power modes in simulator and on device
- Common use cases (seconds display, animations, dynamic complications)
- Known issues and gotchas with sleep callbacks
- Best practices for battery optimization
- Performance considerations
- Real-world implementation examples

**Use this when**: You need to implement features that behave differently when the user is actively viewing the watch vs when it's idle.

**Key sections**:
- Power Mode Fundamentals
- Lifecycle Callbacks
- Implementation Patterns
- AMOLED Display Considerations
- Testing Power Modes
- Common Use Cases
- Known Issues and Gotchas
- Best Practices
- Real-World Example: Red Watch

## How to Use These Notes

### For Human Developers

#### Starting From Scratch
1. Read [quick-reference.md](quick-reference.md) for 30-second overview
2. Copy the minimal watch face template from [quick-reference.md](quick-reference.md)
3. Follow build instructions in [quick-reference.md](quick-reference.md)
4. Refer to [development-patterns.md](development-patterns.md) for specific features
5. Use [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) for deep dives

#### Implementing Specific Features
1. Check [quick-reference.md](quick-reference.md) for code snippets
2. Look in [development-patterns.md](development-patterns.md) for complete patterns
3. Refer to [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) for API details

#### Troubleshooting
1. Check troubleshooting table in [quick-reference.md](quick-reference.md)
2. Review common gotchas in [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md)
3. Search [research-findings.md](research-findings.md) for similar issues

#### Learning More
1. Follow the best tutorial resources listed in [research-findings.md](research-findings.md)
2. Study the patterns in [development-patterns.md](development-patterns.md)
3. Read the advanced topics section in [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md)

### For LLM Agents

#### Task: Create a Watch Face
1. Load [quick-reference.md](quick-reference.md) first for template
2. Reference [development-patterns.md](development-patterns.md) for structure
3. Use [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) for API details
4. Check [research-findings.md](research-findings.md) for decision rationale

#### Task: Answer Questions
1. Check [quick-reference.md](quick-reference.md) for quick facts
2. Dive into [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) for details
3. Reference [research-findings.md](research-findings.md) for context and sources

#### Task: Debug Issues
1. Consult troubleshooting in [quick-reference.md](quick-reference.md)
2. Review gotchas in [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md)
3. Check patterns in [development-patterns.md](development-patterns.md)

#### Task: Extend/Modify Watch Face
1. Identify pattern in [development-patterns.md](development-patterns.md)
2. Reference API in [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md)
3. Follow testing checklist in [development-patterns.md](development-patterns.md)

## Quick Navigation by Topic

### Project Setup
- Quick start: [quick-reference.md](quick-reference.md) → "30-Second Overview"
- Detailed setup: [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) → "Build System"
- Prerequisites: [quick-reference.md](quick-reference.md) → "Prerequisites Checklist"

### Code Examples
- Minimal template: [quick-reference.md](quick-reference.md) → "Minimal Watch Face"
- Patterns: [development-patterns.md](development-patterns.md) → "Watch Face Development Workflow"
- Snippets: [quick-reference.md](quick-reference.md) → "Common Code Snippets"

### Time Display
- Quick formats: [quick-reference.md](quick-reference.md) → "Format Time"
- All patterns: [development-patterns.md](development-patterns.md) → "Time Formatting Patterns"
- API details: [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) → "Time and Date"

### Graphics & Layout
- Drawing basics: [quick-reference.md](quick-reference.md) → "Draw Text"
- Layout patterns: [development-patterns.md](development-patterns.md) → "Layout Patterns"
- Graphics API: [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) → "Graphics System"

### Device Specifics
- FR965 quick facts: [quick-reference.md](quick-reference.md) → "FR965 Specific"
- Detailed specs: [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) → "Forerunner 965 Specifications"
- AMOLED tips: [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) → "AMOLED Considerations"

### Build & Deploy
- Quick commands: [quick-reference.md](quick-reference.md) → "Build & Deploy Commands"
- VS Code workflow: [development-patterns.md](development-patterns.md) → "Recommended Development Flow"
- Build system: [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) → "Build System"

### Troubleshooting
- Quick fixes: [quick-reference.md](quick-reference.md) → "Troubleshooting"
- Common issues: [garmin-connect-iq-knowledge.md](garmin-connect-iq-knowledge.md) → "Troubleshooting"
- Debugging: [development-patterns.md](development-patterns.md) → "Debugging Patterns"

### Vector Fonts & Scaling
- Overview: [vector-fonts-scaling.md](vector-fonts-scaling.md) → "Overview"
- Available fonts: [vector-fonts-scaling.md](vector-fonts-scaling.md) → "Available Vector Fonts on FR965"
- Font sizing: [vector-fonts-scaling.md](vector-fonts-scaling.md) → "Font Sizing"
- Character spacing: [vector-fonts-scaling.md](vector-fonts-scaling.md) → "Character Spacing Control"
- Performance: [vector-fonts-scaling.md](vector-fonts-scaling.md) → "Performance Considerations"
- Examples: [vector-fonts-scaling.md](vector-fonts-scaling.md) → "Real-World Example: Red Watch"

### Power Modes & Sleep Behavior
- Overview: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "Power Mode Fundamentals"
- Lifecycle callbacks: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "Lifecycle Callbacks"
- Implementation patterns: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "Implementation Patterns"
- AMOLED burn-in: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "AMOLED Display Considerations"
- Testing: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "Testing Power Modes"
- Use cases: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "Common Use Cases"
- Known issues: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "Known Issues and Gotchas"
- Best practices: [power-modes-sleep-behavior.md](power-modes-sleep-behavior.md) → "Best Practices"

### Resources
- Best tutorials: [research-findings.md](research-findings.md) → "Best Tutorial Resources Found"
- Official links: [quick-reference.md](quick-reference.md) → "Essential Links"
- Community: [research-findings.md](research-findings.md) → "Key URLs for Future Reference"

## File Sizes & Scope

| File | Lines | Focus | Read Time |
|------|-------|-------|-----------|
| quick-reference.md | ~500 | Fast lookup | 2-5 min |
| development-patterns.md | ~800 | Code patterns | 10-15 min |
| garmin-connect-iq-knowledge.md | ~1000 | Deep technical | 20-30 min |
| research-findings.md | ~800 | Research process | 15-20 min |
| vector-fonts-scaling.md | ~1100 | Vector fonts deep dive | 20-25 min |
| power-modes-sleep-behavior.md | ~1400 | Power modes deep dive | 25-30 min |

## Key Takeaways

### For Red Watch Project
- **Device**: Forerunner 965 (device ID: `fr965`)
- **Display**: AMOLED 454x454, requires black background for battery
- **Language**: Monkey C, similar to Java/JavaScript
- **Font**: FONT_NUMBER_THAI_HOT (largest available)
- **Format**: 24-hour (native API format)
- **Color**: Red on black (user request + AMOLED optimization)

### General Connect IQ
- Well-documented platform with active community
- VS Code is primary IDE (Eclipse deprecated)
- Sideloading via USB is trivial for testing
- Battery optimization is critical for user adoption
- AMOLED displays change power considerations dramatically
- API 4.0.0 is safe baseline for modern devices

### Development Workflow
1. Create minimal project structure
2. Test in simulator (fast iteration)
3. Build for device
4. Sideload via USB
5. Test on actual watch (battery, visibility)
6. Iterate based on real-world usage
7. Optimize for battery
8. Polish and publish (optional)

## Search Keywords for This Documentation

If searching within these files:
- `TODO`: No TODOs present (documentation complete)
- `FIXME`: No fixes needed
- `NOTE`: Important callouts
- `Example`: Code examples
- `Pattern`: Common patterns
- `API`: API references
- `Battery`: Power optimization tips
- `FR965`: Device-specific information
- `AMOLED`: Display-specific considerations

## Maintenance

### Last Updated
- Created: January 2025
- Based on: Connect IQ SDK 7.x, API Level 4.x-5.x
- Target Device: Forerunner 965
- Research Date: January 2025

### What Might Change
- SDK versions (check for updates)
- API additions (new features)
- Device support (new models)
- IDE preferences (tooling evolution)
- Best practices (community consensus)

### What's Stable
- Core Monkey C syntax
- Watch face architecture pattern
- Basic graphics APIs
- Time/date handling
- Sideloading process
- Project structure requirements

## Contributing Knowledge

If adding to these notes:
1. Verify information against official docs
2. Include source URLs for reference
3. Add examples when possible
4. Keep quick-reference concise
5. Put details in garmin-connect-iq-knowledge.md
6. Update this README's navigation

## Related Project Files

These notes complement the main project:
- **[../README.md](../README.md)**: User-facing installation guide
- **[../red-watch-face/](../red-watch-face/)**: Actual watch face implementation
- **[../red-watch-face/manifest.xml](../red-watch-face/manifest.xml)**: Project configuration
- **[../red-watch-face/source/](../red-watch-face/source/)**: Source code

## Questions These Notes Answer

✓ How do I create a Garmin watch face?
✓ What is Monkey C?
✓ How do I set up the development environment?
✓ What's the project structure?
✓ How do I display time in different formats?
✓ How do I optimize for battery?
✓ What's special about AMOLED displays?
✓ How do I deploy to my watch?
✓ What are the best resources for learning?
✓ Where do I find API documentation?
✓ How do I center text on screen?
✓ What fonts are available?
✓ How do power modes work?
✓ What's the device ID for FR965?
✓ How do I publish to the Connect IQ Store?
✓ How do I use scalable/vector fonts?
✓ How do I make fonts larger than built-in sizes?
✓ What vector fonts are available on FR965?
✓ How do I control character spacing?
✓ How do I reduce space between numbers?
✓ What's the maximum font size I can use?
✓ How do power modes (high/low power) work?
✓ How do I show seconds only when actively viewing the watch?
✓ What are onEnterSleep and onExitSleep callbacks?
✓ How do I detect when the user is looking at their watch?
✓ What is AMOLED burn-in protection?
✓ How do I implement battery-efficient watch faces?
✓ How do I test power modes in the simulator?
✓ Why don't my seconds disappear when the watch is idle?

## Credits

Knowledge gathered from:
- Garmin official documentation
- Ottorino Bruni's tutorials
- Community forums
- GitHub open-source projects
- Stack Overflow discussions
- Developer blogs and articles

Special thanks to the Connect IQ developer community for sharing examples and knowledge.

---

**Note**: While these notes are comprehensive, always verify critical information against the official Garmin Connect IQ documentation at https://developer.garmin.com/connect-iq/
