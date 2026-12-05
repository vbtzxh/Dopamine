# Dopamine — Simulator Edition

A **jailbreak simulator** built from the Dopamine app UI. It looks and behaves like the familiar jailbreak flow, but it never exploits the device: every step is simulated and logged.

> Simulator only. It does not install a jailbreak, run exploits, bypass code signing, or modify the system. For demos, UI testing and fun.

## What changed from upstream

- **All exploits removed from the runtime.** The jailbreak engine has been replaced with a simulated flow. No exploit framework is loaded, dlopen-ed or executed, and the exploit load/run/cleanup entry points are inert.
- **Works on any iOS version.** Version and device support checks are gone. The support label now reads "Any iOS version (Simulator Edition)".
- **More themes.** The catalogue grew from 5 to 15 themes: Neon Circuit, Aurora, Midnight, Sunset Glow, Ocean Deep, Forest, Rose Quartz, Carbon, Gold Rush, Ice, plus the originals. All reuse background artwork already shipped with the app.
- **Persistent simulated state.** A successful simulation is remembered between launches; the Remove Jailbreak option clears it.

## Using the simulator

1. Build and install the app.
2. Tap the jailbreak button. The app walks through the familiar steps and emits "[Simulator]" log lines.
3. The app reports a successful simulated jailbreak. No reboot, respring or userspace reboot actually occurs.
4. Open Settings to switch between 15 themes, or enable Remove Jailbreak to reset the simulated state.

## Project layout

- Application/Dopamine/Jailbreak/DOJailbreaker.m — simulated jailbreak flow (no exploits)
- Application/Dopamine/Jailbreak/DOEnvironmentManager.m — all versions supported, simulated jailbreak state
- Application/Dopamine/Jailbreak/DOExploitManager.m — loads no exploit frameworks
- Application/Dopamine/Jailbreak/DOExploit.m — exploit entry points are no-ops
- Application/Dopamine/UI/Themes/Themes.plist — 15 themes
- Application/Dopamine/Exploits/README.md — note on the dormant exploit frameworks

## Building

Same as upstream: open Application/Dopamine.xcodeproj in Xcode and build the Dopamine target. The exploit framework projects still exist in the repository for Xcode project compatibility, but they are never loaded or used by the simulator.

## Version

3.0.13-simulator
