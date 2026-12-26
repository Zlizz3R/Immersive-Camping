<div align="center">

# Immersive Camping

**Working RVs, Campers and Camps for GTA VI**<br>
Walk into the game's campers, sleep in them, change your clothes, and put up a camp beside them that you furnish yourself.

[![Download](https://img.shields.io/github/v/release/Zlizz3R/Immersive-Camping?label=download&color=3ddc84&cacheSeconds=3600)](https://github.com/Zlizz3R/Immersive-Camping/releases/latest)
![Game](https://img.shields.io/badge/GTA%20VI-1.0.2.1-ff7a59)
![VODKA](https://img.shields.io/badge/VODKA-0.9.1-8a93a6)
![VISE](https://img.shields.io/badge/VISE-0.9.0%20or%20newer-8a93a6)
[![License: MIT](https://img.shields.io/badge/license-MIT-3ddc84)](LICENSE)

<img src="docs/camp.webp" width="860" alt="A camp on a green meadow beside an Osprey Journey: chairs, a pavilion with table, a garden gnome and a small dog">

**[▶ Watch the trailer](https://github.com/Zlizz3R/Immersive-Camping/releases/latest/download/Immersive-Camping-Trailer.mp4)** (75 seconds)

</div>

It works with the four campers of the game: **Osprey Journey**, **Willard Moocher**, **Willard Trotter** and the **Voyager** trailer.

## What you can do

**In the camper**
- **Doors that open.** Hold your *enter vehicle* button at the handle and walk in. A tap still gets you into the driver's seat.
- **The game's own bed.** Lie down, set the alarm for morning, noon or evening, sleep, wake up rested. Sleeping saves the game.
- **The game's own wardrobe,** as in a safehouse.
- **Get up from the wheel** of a parked Moocher or Trotter and stay inside.
- **It stays where you park it,** also after you load the game: every camper you buy and the last ones you used.

**Beside the camper**
- **Set up a camp** on the left or the right: fire, chairs and string lights are free, 14 extensions come from a catalog on the table, from the cooler to the workout corner.
- **Use what stands there:** clothes, gun case, two real fishing rods, a camp shower, a yoga mat that fills your focus, kettlebells with the game's own workout, diving gear.
- **Arrange it from above** with the mouse: turn things, lift them, put them on tables. Save up to eight layouts for each camper.
- **Animals.** Take in up to four from the shelters of Leonida: dogs, eleven kinds of cats, strays and wild ones, even a black bear or a panther. They live at your camp. Look at one as you look at people in the game, and you can praise it, scold it or take it along.
- **Set them on somebody.** With a big dog, a panther or a bear beside you, look at a person and send it.
- **They remember how you treat them.** Praise brings an animal closer to you, scolding and violence drive it away.

**Around the camp**
- **Visitors** come walking up: other campers who talk to you, strays, deer. A sign on the camper says whether you want company.
- **Every visitor is somebody.** They have their own stories, ask whether they may sit down by the fire, come alone or in pairs, and some would like to stay for a few days.
- **Rangers.** 27 places, each with a ranger of its own who remembers you. Pay the fine, talk your way out of it, slip them something or make friends and get a permit.
- **In the city** passers-by stop at your door. Not all of them are happy about it.
- **An app on your phone:** a map of where camping is allowed, 27 spots with reviews, the weather for tonight, your campers, a dealer who delivers, your travel journal and 16 badges.

There are no hotkeys to learn. Everything uses the game's own buttons and follows your bindings. The mod speaks English, and German if your game does. It never goes online.

## Pictures

<table>
<tr><td width="50%"><img src="docs/moocher.jpg" alt="A Moocher camp at a lake with deck chairs, pavilion, tent and a pink flamingo float"></td><td width="50%"><img src="docs/night.jpg" alt="A camp at night: string lights, a neon sign and a fire beside the camper"></td></tr>
<tr><td width="50%"><img src="docs/two_campers.jpg" alt="Two campers side by side with a shared camp in the grass"></td><td width="50%"><img src="docs/voyager_tow.jpg" alt="The Voyager trailer behind a pickup"></td></tr>
<tr><td width="50%"><img src="docs/visitor.jpg" alt="A visitor sits by the fire at sunset"></td><td width="50%"><img src="docs/ranger.jpg" alt="Talking to a ranger: pay the fine, slip them something, talk your way out, threaten"></td></tr>
<tr><td width="50%"><img src="docs/shelter.jpg" alt="The animal shelters with a black bear up for adoption"></td><td width="50%"><img src="docs/app.jpg" alt="The phone app: today, map, campers and trip"></td></tr>
</table>

## Install

1. **Close the game.**
2. **[Download the latest release](https://github.com/Zlizz3R/Immersive-Camping/releases/latest)** (`Immersive-Camping-1.0.0.zip`) and unpack it.
3. Press <kbd>Win</kbd>+<kbd>R</kbd>, type `%LOCALAPPDATA%\VODKA` and press Enter. It is the folder with `vodka.exe` in it.
4. **Copy the two folders `scripts` and `plugins`** from the download into it. Windows adds the files to the folders you already have.
5. **Start the game.**

You need **GTA VI 1.0.2.1**, **VODKA** (tested with 0.9.1) and **[VISE](https://github.com/letilav0/VISE) 0.9.0 or newer** (tested with 0.9.10).

**The first camp:** find a camper, or buy one from the dealer in the phone app (second page of the home screen) or at Paradise RV Park. Park it, walk to its back and choose *Set up camp*.

**Remove it:** delete `scripts\immersive_camping.luau`, `scripts\camp_life_voices`, everything in `scripts\lib` that begins with `camp_life`, and `plugins\besitz.asi`. Your saves still load, the game ignores what the mod kept in them.

## Good to know

- **Not together with mods that do the same thing,** such as *Working Campers* or *Sleeping Around – RV Camper*. Every door and bed would answer twice. Remove the other one first.
- **The Voyager needs a tow car with a hitch.** The *Caracara 4x4* has one. Many other pickups don't.
- **Paint and parts** of a parked camper are only kept with *Real Garages VI* installed. Without it the camper has a standard paint after loading.
- **What is `besitz.asi`?** (German for *ownership*.) A small plugin that lets the script play the game's own bed scene, open the wardrobe, use the workout and take a sold camper away again. Without it the mod still runs: you lie down in a simpler way and keep five outfits of your own.
- **Files are called `camp_life`** inside because that was the working title. It is the right mod.

### Known issues

These are known, you don't need to report them:

- Meditating on the yoga mat does not work properly yet. If you seem to be stuck, wait: your character gets up again after about a minute.
- Stroking one of your animals plays no animation.
- The cooler at the camp shows two prompts at once: the game's own for a drink, and the menu of the mod.
- The pillows are not quite in the right place when you lie in bed.
- A fishing rod you put back jumps into the stand instead of being placed there.
- Sleeping in the tent only moves the time forward, without the game's sleep scene, and you wake up standing outside.

### Known limits

- You can't stand up inside the **Journey**. You get in by the side door, sit down in one of its armchairs, rest there or sleep on the mattress in the back. It has no wardrobe and no fridge.
- On a 4:3 screen the row of button hints is cut off while you arrange the camp.

### Not fully tested yet

These are in the mod and pass their tests outside the game, but I have not seen them often enough in it to promise anything:

- the police showing up at a camp in the city
- a trailer with a boat or bike on it that is still loaded after you load the game
- playing with a controller
- larp-more-better or any other launcher than VODKA

If something is odd, [open an issue](https://github.com/Zlizz3R/Immersive-Camping/issues) and attach the lines with `[camp-life]` and `[besitz]` from `vise.log` in the VODKA folder. The whole file can contain your Windows user name.

## Credits

- **sjackp**, whose mod *Sleeping Around – RV Camper* first showed that the game's own bed and wardrobe work inside a camper. The idea is theirs, the code here is my own.
- **letilav0** for [VISE](https://github.com/letilav0/VISE).
- **dazacode**, whose *phone-kit* (MIT) showed how an app gets onto the phone's own screen. Parts of it are adapted here. phone-kit itself thanks *vise-trailer* by bagelshootingvertigo and *Palmshift* by Piixell.
- **Working Campers:** where the doors, beds and seats in the campers are was first measured for that mod.
- **gtadb.org and contributors** for the [GTA VI Landmarks Data](https://map.gtadb.org) (CC BY 4.0).
- **Homestead**, whose list told me which coats the game has for its dogs and cats.
- The voices are made with [Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) (Apache 2.0). No real person and nothing from the game was recorded.

The details are in [CREDITS.md](CREDITS.md). Free and open source under the [MIT license](LICENSE).
The code was written with AI (Claude) and tested by me in the game.
Not affiliated with Rockstar Games, VODKA or VISE.
