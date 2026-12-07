<p align="center"><img src="docs/icon.png" width="120" alt="Ikona Somno"></p>

# Somno

<p align="center"><img src="docs/somno.gif" width="260" alt="Somno demo"></p>

Somno je open source aplikace pro iPhone a Apple Watch, která hlídá iluzi adaptace. Po pár nocích krátkého spánku se přestaneš cítit ospaleji, ale pozornost se dál zhoršuje. Somno porovnává, jak se cítíš, s tím, jak opravdu podáváš výkon, a ozve se, když tě pocit začne klamat.

[Web](https://miastrihavkova.github.io/somno) · [Demo](https://miastrihavkova.github.io/somno/demo.html) · [English](README.md)

> Somno je výzkumný prototyp z univerzitního předmětu translační neurovědy. Nejde o zdravotnický prostředek a nenahrazuje lékařskou radu.

## Jak to funguje

- **Pasivní data:** spánek, tep a HRV, které už iPhone a Apple Watch sbírají v aplikaci Zdraví.
- **Mikrokontrola do 1 minuty:** jeden klik na Karolinské škále ospalosti (KSS) a krátký test reakce. Nemá pevný rozvrh, Somno se zeptá, když roste riziko a ty máš chvilku, a kontrola jde vždy odložit.
- **Varování:** když výkon klesne pod tvůj vlastní normál a ty se pořád cítíš dobře, hodinky ťuknou a navrhnou šlofík, kávu nebo druhý pár očí.

## Detekční funkce

Všechno se porovnává s tvým vlastním normálem, který se nastaví z odpočatých kontrol.

- `V(t) = S(t) + C(t) + f_θ(x(t))` je odhad zhoršení výkonu. S je spánkový tlak z doby bdění a spánkového dluhu za 14 dní, C je cirkadiánní složka a f_θ je osobní korekce, kterou každá kontrola zpřesní.
- `P(t) = (KSS − μ) / σ` je pocit ospalosti proti tvému normálu.
- `I(t) = V(t) − P(t)` je index iluze. Somno varuje, když platí zároveň `I > 1` a `V > 1`.

Stavy jsou čtyři: v pořádku, iluze adaptace, únava, o které víš, a přeceňovaná únava. Model je v [`Somno/Shared/IllusionDetector.swift`](Somno/Shared/IllusionDetector.swift).

## Instalace

Somno zatím není v App Store. Můžeš si ho zdarma sestavit sama nebo sám.

Potřebuješ:

- Mac s Xcode 15 nebo novějším
- iPhone s iOS 17 (nebo simulátor)
- volitelně Apple Watch s watchOS 10
- bezplatné Apple ID

Postup:

```bash
brew install xcodegen
git clone https://github.com/miastrihavkova/somno.git
cd somno
xcodegen generate
open Somno.xcodeproj
```

- V Xcode vyber target `Somno`, otevři Signing & Capabilities a zvol svůj tým. Totéž udělej pro `SomnoWatch`.
- Připoj iPhone a zmáčkni Run.
- Povol přístup k datům ze Zdraví. V simulátoru data ze Zdraví nejsou, takže Somno použije ukázková data a vyzkoušíš ho hned.
- Pokud se aplikace do hodinek nenainstaluje spolu s telefonem, spusť schéma `SomnoWatch` přímo na hodinkách.

Projekt pro Xcode se generuje ze souboru [`project.yml`](project.yml), proto v repozitáři není.

## Struktura projektu

- `Somno/Shared` model, čtení dat z HealthKitu, test reakce, maskot srdíčko (používají obě aplikace)
- `Somno/iOS` aplikace pro iPhone: Dnes, Kontrola, Vývoj, Normál
- `Somno/Watch` aplikace pro Apple Watch: kroužek s indexem iluze a rychlá kontrola
- `Somno/Resources` ikona, barvy, překlady (angličtina a čeština v `Localizable.xcstrings`)
- `docs` web pro GitHub Pages a klikací demo

## Soukromí

Všechna data zůstávají v iPhonu a Apple Watch. Žádný účet, žádný server, žádné sledování. Somno je pro tebe, ne pro zaměstnavatele.

## Výzkum, na kterém Somno stojí

- Van Dongen, H. P. A., Maislin, G., Mullington, J. M., & Dinges, D. F. (2003). The cumulative cost of additional wakefulness. *Sleep, 26*(2), 117–126.
- Zhou, X. et al. (2012). Mismatch between subjective alertness and objective performance under sleep restriction is greatest during the biological night. *Journal of Sleep Research, 21*(1), 40–49.
- Basner, M., Mollicone, D., & Dinges, D. F. (2011). Validity and sensitivity of a brief psychomotor vigilance test (PVT-B) to total and partial sleep deprivation. *Acta Astronautica, 69*(11–12), 949–959.
- Borbély, A. A., Daan, S., Wirz-Justice, A., & Deboer, T. (2016). The two-process model of sleep regulation: A reappraisal. *Journal of Sleep Research, 25*(2), 131–143.
- Daley, M. S. et al. (2024). Wearables to detect independent variables, objective task performance, and metacognitive states. *Machine Learning with Applications, 15*, 100529.

## Zapojení

Issues i pull requesty jsou vítané, stejně jako nové překlady. Kód prosím drž jednoduchý a čitelný.

## Licence

[MIT](LICENSE)
