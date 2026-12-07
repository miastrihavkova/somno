<p align="center"><img src="docs/icon.png" width="120" alt="Somno icon"></p>

# Somno

<p align="center"><img src="docs/somno.gif" width="260" alt="Somno demo"></p>

Somno is an open source app for iPhone and Apple Watch that watches for the illusion of adaptation. After a few nights of short sleep you stop feeling sleepier, but your attention keeps getting worse. Somno compares how you feel with how you actually perform and warns you when the feeling starts to lie.

[Website](https://miastrihavkova.github.io/somno) · [Demo](https://miastrihavkova.github.io/somno/demo.html) · [Česky](README.cs.md)

> Somno is a research prototype from a university course on translational neuroscience. It is not a medical device and does not replace medical advice.

## How it works

- **Passive data:** sleep, heart rate and HRV that your iPhone and Apple Watch already collect in Apple Health.
- **Micro check under 1 minute:** one tap on the Karolinska sleepiness scale (KSS) and a short reaction test. There is no fixed schedule. Somno asks when the risk grows and you have a moment, and the check can always be postponed.
- **Warning:** when your performance drops below your own normal while you still feel fine, the watch taps you and suggests a nap, coffee or a second pair of eyes.

## Detection function

Everything is compared with your own normal, set from rested checks.

- `V(t) = S(t) + C(t) + f_θ(x(t))` is the estimated performance drop. S is sleep pressure from hours awake and sleep debt over 14 days, C is the circadian part, f_θ is a personal correction that every check makes more accurate.
- `P(t) = (KSS − μ) / σ` is how sleepy you feel compared with your normal.
- `I(t) = V(t) − P(t)` is the illusion index. Somno warns when `I > 1` and `V > 1` at the same time.

The four states are: all good, illusion of adaptation, fatigue you notice, overestimated fatigue. The model is in [`Somno/Shared/IllusionDetector.swift`](Somno/Shared/IllusionDetector.swift).

## Install

Somno is not in the App Store yet. You can build it yourself for free.

You need:

- a Mac with Xcode 15 or newer
- an iPhone with iOS 17 (or the simulator)
- optionally an Apple Watch with watchOS 10
- a free Apple ID

Steps:

```bash
brew install xcodegen
git clone https://github.com/miastrihavkova/somno.git
cd somno
xcodegen generate
open Somno.xcodeproj
```

- In Xcode select the `Somno` target, open Signing & Capabilities and pick your team. Do the same for `SomnoWatch`.
- Connect your iPhone and press Run.
- Allow access to Health data. On the simulator there is no Health data, so Somno uses sample data and you can try it right away.
- If the watch app does not install together with the phone app, run the `SomnoWatch` scheme directly on the watch.

The Xcode project is generated from [`project.yml`](project.yml), so it is not stored in the repository.

## Project structure

- `Somno/Shared` model, HealthKit reader, reaction test, heart mascot (used by both apps)
- `Somno/iOS` iPhone app: Today, Check, Trends, Normal
- `Somno/Watch` Apple Watch app: illusion ring and quick check
- `Somno/Resources` icon, colors, translations (English and Czech in `Localizable.xcstrings`)
- `docs` website for GitHub Pages and the clickable demo

## Privacy

All data stays on your iPhone and Apple Watch. There is no account, no server and no tracking. Somno is meant for you, not for your employer.

## Research behind Somno

- Van Dongen, H. P. A., Maislin, G., Mullington, J. M., & Dinges, D. F. (2003). The cumulative cost of additional wakefulness. *Sleep, 26*(2), 117–126.
- Zhou, X. et al. (2012). Mismatch between subjective alertness and objective performance under sleep restriction is greatest during the biological night. *Journal of Sleep Research, 21*(1), 40–49.
- Basner, M., Mollicone, D., & Dinges, D. F. (2011). Validity and sensitivity of a brief psychomotor vigilance test (PVT-B) to total and partial sleep deprivation. *Acta Astronautica, 69*(11–12), 949–959.
- Borbély, A. A., Daan, S., Wirz-Justice, A., & Deboer, T. (2016). The two-process model of sleep regulation: A reappraisal. *Journal of Sleep Research, 25*(2), 131–143.
- Daley, M. S. et al. (2024). Wearables to detect independent variables, objective task performance, and metacognitive states. *Machine Learning with Applications, 15*, 100529.

## Contributing

Issues and pull requests are welcome, also new translations. Please keep the code simple and readable.

## License

[MIT](LICENSE)
