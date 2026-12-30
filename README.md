# Mini hra, která se sama sestaví a sama aktualizuje

Chytáš hvězdy do košíku. Hlavně si na ní ale vyzkoušíš, jak funguje build na GitHubu a aktualizace z něj.

```
TY                    GITHUB                          HRÁČ
změníš kód     →      pustí testy              
zvýšíš verzi          sestaví MiniHra.exe      →      hra se při startu zeptá na verzi,
git push              vydá novou verzi                stáhne ji, ověří a přepne se
```

## Čtyři soubory, na kterých to stojí

| Soubor | Co dělá |
|---|---|
| `project.godot` | je v něm číslo verze, `config/version="1.0.0"` |
| `.github/workflows/vydani.yml` | recept, podle kterého GitHub hru sestaví a vydá |
| `aktualizace.gd` | hra se zeptá na novou verzi, stáhne ji a vymění se |
| `test.gd` | testy; když selžou, nic nevyjde |

## Lekce 1: První vydání

Příkazy pouštěj v PowerShellu, jeden po druhém.

```powershell
cd "$HOME\Documents\mini-hra"
```
```powershell
git init -b main
```
```powershell
git add .
```
```powershell
git commit -m "feat: první verze mini hry"
```
```powershell
gh repo create mini-hra --public --source . --push
```

Poslední příkaz založí na tvém GitHubu **veřejné** repo a pošle tam kód. Veřejné být musí,
jinak by si hra bez přihlášení nic nestáhla.

Sleduj, jak GitHub pracuje (nebo si v repu otevři záložku **Actions**):

```powershell
gh run watch
```

Až to doběhne, na stránce repa v části **Releases** bude verze 1.0.0. Stáhni si odtud `MiniHra.exe`,
dej ho třeba na plochu a spusť. Windows se napoprvé zeptá, protože hra nemá placený podpis:
**Další informace → Přesto spustit**.

## Lekce 2: Hra se aktualizuje sama

1. V `hra.gd` změň něco, co uvidíš, třeba `const POZADI := Color("402040")`.
2. V `project.godot` zvyš verzi na `config/version="1.0.1"`.
3. Pošli to:

```powershell
git commit -am "feat: fialové pozadí"
```
```powershell
git push
```

Počkej, až to v Actions doběhne, a pak spusť **starou** hru z plochy. Sama se přepne na 1.0.1.

**Co se stalo:** hra si stáhla malý `verze.json`, viděla v něm 1.0.1 a stáhla nový EXE. Běžící EXE
Windows přepsat nedovolí, ale přejmenovat ano. Hra se proto přejmenovala na `.stara`, na její místo
dala novou, spustila ji a skončila. Nová pak starou smazala.

## Lekce 3: Změna bez nové verze

Změň barvu koše, ale číslo verze nech. Pošli to a podívej se do Actions: hra se sestaví, ale nevydá.
**Vydání řídí jen číslo verze.**

## Lekce 4: Rozbij to schválně

V `hra.gd` změň v `je_v_kosi` znaménko `<=` na `>`, zvyš verzi a pošli to. V Actions uvidíš červený
křížek u kroku 3 a žádná verze nevyjde. K hráčům se rozbitá hra nedostala. Pak to vrať a pošli znovu.

## Kontrola, že tomu rozumíš

<details><summary>Proč se u souboru kontroluje SHA-256?</summary>

Pozná se tím soubor stažený jen napůl nebo poškozený. Hra by jinak spustila rozbité EXE a už by se neopravila.
</details>

<details><summary>Proč je 1.10.0 novější než 1.9.0?</summary>

Verze se porovnává po číslech a 10 je víc než 9. Jako text by to vyšlo obráceně, proto `cisla()` v `aktualizace.gd`.
</details>

<details><summary>Co se stane, když je hráč offline?</summary>

Hra napíše, že to nevyšlo, a pustí ho hrát tu verzi, kterou má.
</details>

<details><summary>Kde vzal GitHub právo vydat novou verzi?</summary>

Z `permissions: contents: write` v receptu. Klíč `github.token` si pro každý běh vyrobí sám, žádné heslo nikam nevkládáš.
</details>
