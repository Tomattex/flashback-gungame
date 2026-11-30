// Readable reference copy - original obfuscated name: §_-8J§
package
{
   import mainmenu.CloseButton;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol715")]
   public class UpdateNewsWindow extends MovieClip
   {
      
      public var scrollbar:SimpleButton;
      
      public var newsTextMask:MovieClip;
      
      public var nextbutton:SimpleButton;
      
      public var datetext:TextField;
      
      public var scrollbartrack:MovieClip;
      
      public var closeXButton:CloseButton;
      
      public var maintext:TextField;
      
      public var previousNewsButton:SimpleButton;
      
      private var currentNewsIndex:Number;
      
      private var _newsItems:Array;
      
      private var scrollDragOffsetY:Number;
      
      public function UpdateNewsWindow()
      {
         super();
         this.populateNewsItems();
         this.nextbutton.addEventListener(MouseEvent.CLICK,this.onNextNewsClicked);
         this.previousNewsButton.addEventListener(MouseEvent.CLICK,this.onPreviousNewsClicked);
         this.currentNewsIndex = this._newsItems.length - 1;
         this.showNewsItem(this.currentNewsIndex);
         this.closeXButton.addEventListener(MouseEvent.CLICK,this.onCloseXClicked);
         this.maintext.mask = this.newsTextMask;
         this.scrollbar.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollbarMouseDown);
      }
      
      private function showNewsItem(param1:Number) : *
      {
         this.currentNewsIndex = param1;
         this.maintext.text = this._newsItems[this.currentNewsIndex].main;
         this.datetext.text = this._newsItems[this.currentNewsIndex].date;
         this.previousNewsButton.visible = true;
         this.nextbutton.visible = true;
         if(this.currentNewsIndex == 0)
         {
            this.previousNewsButton.visible = false;
         }
         else if(this.currentNewsIndex == this._newsItems.length - 1)
         {
            this.nextbutton.visible = false;
         }
         this.maintext.height = this.maintext.textHeight + 5;
         if(this.maintext.numLines > 14)
         {
            this.maintext.width = 327;
            this.scrollbar.visible = true;
            this.scrollbartrack.visible = true;
         }
         else
         {
            this.maintext.width = 342;
            this.scrollbar.visible = false;
            this.scrollbartrack.visible = false;
         }
         this.scrollbar.y = -72;
         this.maintext.y = -72;
      }
      
      public function get latestNewsId() : Number
      {
         return this._newsItems.length - 1;
      }
      
      private function onNextNewsClicked(param1:MouseEvent) : *
      {
         this.showNewsItem(++this.currentNewsIndex);
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function onPreviousNewsClicked(param1:MouseEvent) : *
      {
         this.showNewsItem(--this.currentNewsIndex);
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function onNewsScrollUp(param1:MouseEvent) : *
      {
         --this.maintext.scrollV;
      }
      
      private function onNewsScrollDown(param1:MouseEvent) : *
      {
         ++this.maintext.scrollV;
      }
      
      private function onCloseXClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("closeClicked"));
      }
      
      private function populateNewsItems() : *
      {
         this._newsItems = new Array();
         this._newsItems.unshift({
            "date":"June 20th 2016",
            "main":"-Bullets now fire from the correct position\n-Fixed a security flaw that allowed you to log in as other players without their passwords, and another that allowed players to bypass the password on rooms"
         });
         this._newsItems.unshift({
            "date":"June 17th 2015",
            "main":"-YouTube jukebox is now working again"
         });
         this._newsItems.unshift({
            "date":"October 20th 2014",
            "main":"-Fixed bug causing the clan center not to load correctly"
         });
         this._newsItems.unshift({
            "date":"October 11th 2014",
            "main":"-Imposed limit of 50 members per clan"
         });
         this._newsItems.unshift({
            "date":"October 10th 2014",
            "main":"-Improved database so that the list of levels loads much faster and causes less strain on the server"
         });
         this._newsItems.unshift({
            "date":"October 8th 2014",
            "main":"-Fixed bug causing \\ symbols to appear in clan names and tags\n-Fixed bug causing other players positions to be shown incorrectly on the hosts machine and therefore cause hits to register incorrectly and suicides to happen when they shouldn\'t\n-Improved appearance of some notification windows"
         });
         this._newsItems.unshift({
            "date":"October 7th 2014",
            "main":"-Fixed bug causing people to lose gold if they quit the game immediately after receiving it\n-Clan tag now only shown on the tab board to avoid confusion and impersonation\n-Moved new update exclamation marks to correct position\n-Clan members can now see a list of everybodys XP share and total contribution in the clan\n-Phaser damage increased from 7 to 10"
         });
         this._newsItems.unshift({
            "date":"October 2nd 2014",
            "main":"-Clan system added! Anyone can create and join a clan. Clans can have XP contributed to them by their members, which causes them to level up\n-New game currency: gold. This will replace unlock points which will soon be phased out when the new item system is introduced. You get one gold per 10xp, and gold is always given to the player, rather than their clan.\n-Added a daily XP limit of 1500xp to prevent exploits and farming. This value may be adjusted to find the right balance\n-XP is now also earned by using the editor, with 1xp earned for every change made\n-XP bar changed to also show the amount of gold you have, and the total amount of XP you have contributed to your clan\n-Reduced CPU usage by ~20%"
         });
         this._newsItems.unshift({
            "date":"September 1st 2014",
            "main":"-New weapon: Phaser!\n-Fixed bug causing beams to travel further when fired diagonally\n-Minor improvements to the netcode which should mean that games get slightly less laggy when lots of players are in the room"
         });
         this._newsItems.unshift({
            "date":"August 29th 2014",
            "main":"-Improved weapons so that firing over ledges is easier, and bottle rockets can\'t be fired downwards through walls. It looks like bullets come out of your characters head, but character graphics are going to be replaced soon.\n-Improved explosion gibs to be less erratic"
         });
         this._newsItems.unshift({
            "date":"August 28th 2014",
            "main":"-Fixed the kill notification not showing in CTF mode\n-Added sounds for flag taken and enemy team captures your flag"
         });
         this._newsItems.unshift({
            "date":"August 27th 2014",
            "main":"-Reduced lag: fixed large lag spikes occuring as a new player is joining when there are lots of players already in the room, and joining games is also faster"
         });
         this._newsItems.unshift({
            "date":"August 20th 2014",
            "main":"-Fixed deathmatch mode not working"
         });
         this._newsItems.unshift({
            "date":"August 15th 2014",
            "main":"-Added some nice interface transitions\n-Fixed players positions (1st/2nd/etc) being shown incorrectly\n-Press escape in game to open main menu"
         });
         this._newsItems.unshift({
            "date":"August 13th 2014",
            "main":"-In team games the scores and time remaining is now shown at the top of the screen\n-DM/TDM/CTF rounds now last 6 minutes\n-Added players country flags onto tab board\n-In non team games a players position is shown next to their name\n-Plasma rifle projectile sprite changed\n-Changed some bullets to light up at night so they\'re easier to see\n-Spawns flash to show which one is selected\n-Fixed bug causing controls to stick if tab key pressed while editor open\nIn newly created games you now start with $300 instead of $200\n-Improved the first jetpack to be easier for new players to use effectively\n-Reduced price of Standard jetpack to $200\n-Jetpack statistics simplified\n-Fixed bug causing huge maps to become corrupted when saved, and another bug where maps which were very wide or tall refused to save at all"
         });
         this._newsItems.unshift({
            "date":"August 8th 2014",
            "main":"-Fixed bug causing the entire game to freeze\n-Made some bullets slightly easier to see\n-On the join game list you can now click a column title to sort by that column\n-Jukebox lights up when it\'s playing, dims when it isn\'t\n-Kill notification now stays on screen the correct amount of time regardless of your framerate"
         });
         this._newsItems.unshift({
            "date":"August 7th 2014",
            "main":"-Added /kick command\n-Game mode now shown on room list\n-Thumbnail preview of maps now shown when you hover over a map in the map list, maps uploaded before this update won\'t have a thumbnail, just load it up and save it again (overwriting the old one) to add the thumbnail"
         });
         this._newsItems.unshift({
            "date":"August 6th 2014",
            "main":"-Upgraded join window to new graphics, and added flags for the country the game is being hosted from. More improvements to come\n-Made projectiles framerate independent, should improve lag"
         });
         this._newsItems.unshift({
            "date":"August 6th 2014",
            "main":"-New gamemode: Survival! When you die you will lose all of your items and money, and your score resets. When killing another player your score and money increases by half of their score.\n-Added a global scoreboard for Survival mode scores\n-Your name is now highlighted on the scoreboard\n-Crossbow cost reduced from $700 to $500\n-XM1014 cost increased from $700 to $950\n-Fixed bug where the bloodsucker would cause suicide kills to be given to yourself"
         });
         this._newsItems.unshift({
            "date":"August 4th 2014",
            "main":"-Improved the order rooms are shown in on the join window, rooms near the top are more likely to be lag free. Also the room you\'re currently in is no longer hidden from the room list, and is shown in dark blue instead. \n-Added sound for jetpack running out of fuel\n-Modified menu mouse over sound pitch very slightly\n-Slightly modified daylight background\n-Increased time for a suicide to be granted as a kill from 10 seconds to 15 seconds\n-Fixed signposts not opening properly if they were positioned next to each other\n-Jukebox controls now invisible if not hosting"
         });
         this._newsItems.unshift({
            "date":"July 29th 2014",
            "main":"-Desert Eagle sound replaced\n-Improved server communication reliability\n-Players can now register without leaving their current game\n-Login details can now be remembered as soon as you register\n-Fixed bug causing level edits to be communicated incorrectly"
         });
         this._newsItems.unshift({
            "date":"July 28th 2014",
            "main":"-Big improvements to the level editor, now much easier to select the block you want\n-Editor shortcuts can now also be changed in the settings window\n-Slightly increased the regular jump height so it\'s easier to jump up two blocks"
         });
         this._newsItems.unshift({
            "date":"July 27th 2014",
            "main":"-Added ability to change the game controls, go to the settings window to do this. There are no controls for the level editor because it is soon going to be changed to a much more intuitive system. In the meantime you\'ll want to avoid using M, G, U, K and -/+ for anything as the editor still uses these\n-Added new music for when a game has been created\n-Default map when creating a game is now the blank one"
         });
         this._newsItems.unshift({
            "date":"July 25th 2014",
            "main":"-Fixed bug causing players to get stuck on the spawn window if they were killed right as they spawned\n-If a block is removed from under you while you\'re editing a sign, the sign is saved and the controls no longer stick\n-Removing a signpost then putting a signpost back where it was doesn\'t show the old text any more\n-Password entry box upgraded to new graphics\n-Nighttime lighting made slightly brighter\n-Added option to disable panning backgrounds\n-Performance improved by up to 5%\n-Fixed gore option resetting to on, and disabling gore now also removes the blood splatter notification when you kill an enemy\n-Player pointers now show flags too"
         });
         this._newsItems.unshift({
            "date":"July 23rd 2014",
            "main":"-Host can now set how much money all players start with\n-When suiciding the kill is now granted to the player that last damaged you within the last 10 seconds, this is to stop people using /suicide to get full health back after a fight with no penalty\n-Falling off the world and suicides now shown in the top left\n-Scores now reset correctly after a DM/TDM/CTF round\n-Fixed small bug that meant main menu buttons could still be clicked even when they weren\'t visible\n-Upgraded connecting window to new graphics"
         });
         this._newsItems.unshift({
            "date":"July 21st 2014",
            "main":"-Game settings are now saved along with a level, and default music can be saved too\n-Added settings to main menu\n-Added ambient music, which can be disabled from the settings menu\n-Mute and unmute commands removed as they\'re now redundant"
         });
         this._newsItems.unshift({
            "date":"July 18th 2014",
            "main":"-New block added: water. You move slowly through water but can still fire weapons, and don\'t have to come up for air. Currently you will appear behind scenery if you\'re in water, I\'m waiting to see if this is a problem\n-New weapon added: Blood Sucker\n-New item slot and 3 new items added: boots\n-Fixed small bug in deathmatch\n-Glock fire rate increased to be the same as the M92, but reload time increased from 1.3s to 1.6s\n-Swiftpack recharge rate increased from 17.5/s to 28/s"
         });
         this._newsItems.unshift({
            "date":"July 16th 2014",
            "main":"-Improved behavour of game modes: games now start automatically when there are 2 or more players, and restart automatically, and fixed some bugs too\n-Register, update news, host disconnected boxes upgraded to new graphics\n-Fixed bug causing players to spawn miles away from the level at the start of a deathmatch\n-New spawn window no longer waits for the animation to finish before releasing the controls"
         });
         this._newsItems.unshift({
            "date":"July 11th 2014",
            "main":"-Left/right buttons on the spawn window now move you left and right across the level\n-New command, type /mute to kill all game sound, /unmute to get it back\n-Graph of number of players online over the last 48 hours added to main menu\n-Main menu option Create Game is now Start Game\n-Fixed bug causing enter to bring up the buy window after pressing tab\n-Offscreen player pointer font changed\n-Games you have been kicked from now shown in red\n-Level editor instructions improved slightly"
         });
         this._newsItems.unshift({
            "date":"July 10th 2014",
            "main":"-Added damage indicators on the edge of the screen when you get hit\n-Fixed flags sometimes disappearing when changing game mode\n-Upgraded spawn box to new graphics\n-Upgraded HUD elements to new graphics\n-Shop button now always visible\n-Minor graphical improvements to XP bar"
         });
         this._newsItems.unshift({
            "date":"July 8th 2014",
            "main":"-Game juicified\n-Added camera recoil\n-Added some new scenery blocks"
         });
         this._newsItems.unshift({
            "date":"July 7th 2014",
            "main":"-Host can now kick players from the tab board\n-Terrain now takes damage very quickly and respawns very quickly\n-Anti farm measures introduced\n-Fixed bug causing the interface to freeze when backing out of connecting to a room\n-Fixed bug causing boosters to take damage from beams\n-Fixed bug caused by taking fall damage on the far left side of the map\n-Fixed there being no walk sound on top of indestructible blocks\n-Fixed minor booster graphical bug\n-Fixed bug causing background particles to jump"
         });
         this._newsItems.unshift({
            "date":"July 3rd 2014",
            "main":"-CPU usage reduced by 20-25%\n-New kill graphics"
         });
         this._newsItems.unshift({
            "date":"July 2nd 2014",
            "main":"-Terrain damage system updated. Now ground blocks take damage, but gates and crates do not. Currently terrain will respawn after 20 seconds.\n-Added new indestructible ground blocks. Use them to line spawn rooms or anywhere you don\'t want players to be able to reach\n-Average pings tweaked\n-Fixed bug that caused particles to get stuck on constantly\n-Crates corners smoothed slightly"
         });
         this._newsItems.unshift({
            "date":"June 29th 2014",
            "main":"-Added average ping to room list\n-Fixed bug in yesterdays update that caused the chat to wipe\n-Dedicated servers now correctly show the number of players"
         });
         this._newsItems.unshift({
            "date":"June 28th 2014",
            "main":"-New weapon released: Flak Cannon\n-Visual update: New HUD graphics, more coming soon. Daylight background tweaked to be less distracting\n-Fixed bug that meant a room became unjoinable if the host pressed \'next\' on the jukebox before a song had been loaded\n-Removed flag capture rewards"
         });
         this._newsItems.unshift({
            "date":"June 24th 2014",
            "main":"-New weapon coming on Saturday\n-All gamemodes now updated to new kill reward system\n-Scoreboard shows proper ordering in all modes\n-Taking and capturing the flag now gives $50/$300\n-Some flag related sounds added\n-Fixed bug causing narrow gaps to be difficult to enter\n-Fixed numerous bugs in Deathmatch mode"
         });
         this._newsItems.unshift({
            "date":"June 19th 2014",
            "main":"-Type /changelevel in game to load any level\n-Different weapons now give different amounts of money per kill. Powerful weapons give less money than weak weapons.\n-Weapon refund rate dropped from 80% to 60%\n-Money notifications re-added\n-AK47 and Rocket Launcher weight increased\n-Tutorial option added to main menu\n-Level load window now shows Featured maps by default"
         });
         this._newsItems.unshift({
            "date":"June 18th 2014",
            "main":"-Hotkeys changed, press E to toggle edit mode, T to edit signs\n-Improved login and main menu graphics\n-Dedicated servers in the UK and EU are now online, more improvements to come"
         });
         this._newsItems.unshift({
            "date":"June 11th 2014",
            "main":"-Fixed bug that caused a games hosts CPU usage to continually rise. Official, low ping dedicated servers in the US are coming soon!"
         });
         this._newsItems.unshift({
            "date":"June 9th 2014",
            "main":"-Added flag returned particle effect and sound"
         });
         this._newsItems.unshift({
            "date":"June 8th 2014",
            "main":"-Added respawn particle effect and sound\n-Flag notifications now shown in sandbox mode"
         });
         this._newsItems.unshift({
            "date":"May 23rd 2014",
            "main":"-Host can now set the amount of light in a level by pressing K in the level editor\n-Host can now set whether a game is free for all or team based while in sandbox mode\n-Free spawn option has been removed\n-If there are no spawnpoints for the selected team, you cannot spawn, unless there are no spawn points at all on the map. Previously if there were no spawnpoints for your team, you could spawn anywhere.\n-Beretta and Deagle fire sound effects volume reduced\n-Fixed bug that meant hits sometimes didnt register if a player was stood against a wall\n-Fixed interface bug that meant you ended up at a blank screen"
         });
         this._newsItems.unshift({
            "date":"May 21st 2014",
            "main":"-Login window streamlined to be less confusing for new players\n-Weapons can now be unlocked from the same window they can be purchased from\n-In game unlocks button removed as it is now redundant"
         });
         this._newsItems.unshift({
            "date":"May 20th 2014",
            "main":"-Gates can no longer be shot through, cannot fire while standing inside one, and you cannot pass through them while carrying a flag\n-Guests have (guest) shown after their name to stop impersonation\n-Usernames in chat shown in different colour to message\n-Fixed exploit that could cause a room to become unjoinable\n-Fixed bug causing Jukebox to play for newly joining players even if the host had previously stopped it\n-Fixed exploit allowing guest names to contain return characters"
         });
         this._newsItems.unshift({
            "date":"May 19th 2014",
            "main":"-Room list speed improved, and now shows if PVP/Edit are enabled\n-New login interface graphics, the entire game will soon be converted to this style"
         });
         this._newsItems.unshift({
            "date":"April 30th 2014",
            "main":"-Can now choose whether levels are public or not. If they\'re not public, they won\'t appear under the \'all\' tab of the level browser\n-Fixed bug causing levels to be duplicated\n-Fixed player movement bug\n-Fixed weapon unlock bug"
         });
         this._newsItems.unshift({
            "date":"April 29th 2014",
            "main":"-Online level database added. Additions and fixed will be coming over the next few days. Click \'level vault\' when creating a room to choose from all the levels other players have saved. Currently only one account is considered the \'map author\' and this is the person who was hosting when the map was first saved. Soon you will be able to add other players as authors, and all authors have equal rights over the level. \n-New commands added: /favourite and /unfavourite, to add the current level to your favourites list. You must be logged in, and the level must have been saved to the database."
         });
         this._newsItems.unshift({
            "date":"April 11th 2014",
            "main":"-Sideways boosters added\n-Bullets, grenades, rockets etc all affected by boosters\n-Fixed bug introduced in last update that meant that you could shoot teammates\n-Update news box re-added\n-When levelling up receive notification that you\'ve received an unlock point\n-Adjusted level up boundaries\n-Unlocks button added to bottom of screen\n-Fixed bug causing grenades not to explode\n-In game chat font size reduced, 5 lines now visible instead of 4"
         });
         this._newsItems.unshift({
            "date":"April 9th 2014",
            "main":"-All weapons and items now need to be unlocked with unlock points. You get 1 unluck point every time you level up.\n-New weapon added: grenade launcher!\n-Fixed bug that meant that sometimes clients would disagree on whether or not a player had died from fall damage"
         });
         this._newsItems.unshift({
            "date":"March 28th 2014",
            "main":"-Account system added"
         });
         this._newsItems.unshift({
            "date":"March 12th 2014",
            "main":"-Improved level up notification"
         });
         this._newsItems.unshift({
            "date":"March 11th 2014",
            "main":"-XP bar added. The system is incomplete, currently levelling up does nothing, and your levels will be lost when you close the game. A full account system is coming soon, along with unlocks for levelling up\n-Fixed \'killed by empty\' bug"
         });
         this._newsItems.unshift({
            "date":"March 10th 2014",
            "main":"-Added new block: booster\n-Added background particles"
         });
         this._newsItems.unshift({
            "date":"March 6th 2014",
            "main":"-Fixed bug causing graphics not to show when changing level\n-Fixed bug causing signposts placed at the edge of the world not to appear\n-Added wood sound when walking on crates\n-No longer need to be host to use /listlevels command"
         });
         this._newsItems.unshift({
            "date":"March 5th 2014",
            "main":"-New block added: destructible crate\n-Changed terrain damage system, normal blocks no longer take damage, only destructible crates do. The terrain damage option is still available but will be removed soon\n-New level: CTF Cavern"
         });
         this._newsItems.unshift({
            "date":"March 4th 2014",
            "main":"-Environment lighting system added\n-CPU usage reduced by 20%+"
         });
         this._newsItems.unshift({
            "date":"Feb 25th 2014",
            "main":"-Added ability to change level without restarting the game room. As host use /changelevel levelname and /listlevels to see all your levels\n-New weapon added: Bottle Rockets!\n-Reload time remaining shown over weapon in HUD\n-Can no longer change weapon while reloading"
         });
         this._newsItems.unshift({
            "date":"Feb 21st 2014",
            "main":"-New block added: Gates. These are either red or blue. If you are on the same team as the block colour, you can pass through and shoot through the block. If you are on a different team, the block behaves normally. Useful for creating rooms that only one team can enter, and defensive fortifications to shoot out of"
         });
         this._newsItems.unshift({
            "date":"Feb 19th 2014",
            "main":"-Added new HUD graphics\n-Jetpack particles now positioned correctly"
         });
         this._newsItems.unshift({
            "date":"Feb 18th 2014",
            "main":"-Added character customisation\n-Fixed bug that meant that players with spaces in their names could not have commands issued to them"
         });
         this._newsItems.unshift({
            "date":"Feb 16th 2014",
            "main":"-Added option to start a match without resetting players inventory\n-You now get 80% of a weapon price back when you sell it, up from 50%\n-Decreased kill reward from $100 to $75\n-Start with $200, and less money received periodically\n-Rocket launcher buffed, now fires 3 rockets before needing to be reloaded, instant kill on direct hit, price doubled to $2000\n-AK47 price increased to $2500\n-Shock rifle fire rate reduced from 120rpm to 100rpm\n-Kill notifications now show team colour\n-Fixed bug causing controls to stick\n-Weapon weights now shown correctly"
         });
         this._newsItems.unshift({
            "date":"Feb 15th 2014",
            "main":"-New commands added, including the ability to grant or revoke edit priviliges to individual users\n-Numerous bug fixes"
         });
         this._newsItems.unshift({
            "date":"Feb 12th 2014",
            "main":"-New shotgun added: Enforcer\n-After a match the game stays in that mode instead of returning to sandbox\n-Fixed bug causing sounds to sometimes continue playing after leaving a room\n-New stock map: CTF Valley\n-Desert Eagle price reduced from 500 to 450\n-Fixed bug that meant only the host received flag taken notifications\n-Fixed bug causing fall damage sound to play when falling off the world"
         });
         this._newsItems.unshift({
            "date":"Feb 11th 2014",
            "main":"-Improved lag compensation\n-CTF mode added\n-New jetpack: Swiftpack\n-Standard Jetpack price reduced to 300\n-Fall damage implemented"
         });
         this._newsItems.unshift({
            "date":"Feb 8th 2014",
            "main":"-Type /suicide into chat to kill yourself\n-Always start with a Beretta\n-Atomic jetpack capacity dropped to 300 from Infinite\n-Atomic jetpack recharge rate set at 14/s\n-AK47 damage dropped from 20 to 15\n-AK47 reload time increaed from 1.5 seconds to 2.5 seconds\n-Shock rifle damage increased from 25 to 35\n-Weapons now listed in order of price\n-Default room size set at 8\n-Performance improved\n-Fixed numerous bugs"
         });
      }
      
      private function onScrollbarMouseDown(param1:MouseEvent) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.addEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
         this.scrollDragOffsetY = param1.localY;
      }
      
      private function onScrollbarDrag(param1:MouseEvent) : *
      {
         this.scrollbar.y = this.mouseY - this.scrollDragOffsetY;
         var _loc3_:* = 148 - this.scrollbar.height;
         this.scrollbar.y = Math.max(this.scrollbar.y,-72);
         this.scrollbar.y = Math.min(this.scrollbar.y,_loc3_);
         var _loc4_:* = (this.scrollbar.y - -72) / (_loc3_ - -72);
         this.maintext.y = -72 - Math.max(this.maintext.height + 5 - this.newsTextMask.height,0) * _loc4_;
      }
      
      private function onScrollbarMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
      }
   }
}

