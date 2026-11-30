// Readable reference copy - original obfuscated name: §_-7V§.§_-I2§
package clans
{
   import emblems.EmblemData;
   import events.*;
   import flash.display.MovieClip;
   import flash.events.Event;
   
   public class ClanScreen extends MovieClip
   {
      
      public static var myClanID:Number;
      
      public static var myClanBio:String;
      
      public static var myClanStatus:String;
      
      public static var myClanName:String;
      
      public static var myClanTag:String;
      
      public static var myClanEmblemData:EmblemData;
      
      public static var myClanRank:Number;
      
      public static var myClanLevel:Number;
      
      public static var myClanXP:Number;
      
      private var clanMainMenu:ClanMainMenu;
      
      private var foundClanScreen:FoundClanScreen;
      
      private var clanFrontPageScreen:ClanFrontPage;
      
      private var myClanScreen:MyClanScreen;
      
      public function ClanScreen()
      {
         super();
         this.initClanScreen();
      }
      
      private function initClanScreen() : *
      {
         this.clanMainMenu = new ClanMainMenu();
         addChild(this.clanMainMenu);
         this.clanMainMenu.addEventListener("switchToFoundClan",this.switchToFoundClan);
         this.clanMainMenu.addEventListener("switchToMyClan",this.switchToMyClan);
         this.clanMainMenu.addEventListener("returnClicked",this.onCloseRequested);
         this.clanMainMenu.addEventListener(ShowClanFrontEvent.SHOW_FRONT,this.onShowClanFront);
      }
      
      private function switchToFoundClan(param1:Event) : *
      {
         this.foundClanScreen = new FoundClanScreen();
         addChild(this.foundClanScreen);
         this.foundClanScreen.addEventListener("returnClicked",this.closeFoundClanScreen);
         this.foundClanScreen.addEventListener("newClanCreated",this.onNewClanCreated);
      }
      
      private function onNewClanCreated(param1:Event) : *
      {
         this.closeFoundClanScreen(null);
         this.clanMainMenu.reloadData();
      }
      
      private function closeFoundClanScreen(param1:Event) : *
      {
         removeChild(this.foundClanScreen);
         this.foundClanScreen = null;
      }
      
      private function switchToMyClan(param1:Event) : *
      {
         this.myClanScreen = new MyClanScreen();
         addChild(this.myClanScreen);
         this.myClanScreen.addEventListener("returnClicked",this.closeMyClanScreen);
         this.myClanScreen.addEventListener("showOwnClanFrontPage",this.showOwnClanFrontPage);
         this.myClanScreen.addEventListener("quitClan",this.onQuitClan);
      }
      
      private function onQuitClan(param1:Event) : *
      {
         this.closeMyClanScreen(null);
         myClanID = NaN;
         myClanBio = "";
         myClanStatus = "";
         myClanName = "";
         myClanTag = "";
         myClanEmblemData = new EmblemData();
         GunGameMain.localPlayerAccount.playerStats.xpClanRatio = 0;
         this.clanMainMenu.reloadData();
      }
      
      private function closeMyClanScreen(param1:Event) : *
      {
         removeChild(this.myClanScreen);
         this.myClanScreen = null;
         this.clanMainMenu.reloadData();
      }
      
      private function onCloseRequested(param1:Event) : *
      {
         dispatchEvent(new Event("close"));
      }
      
      private function showOwnClanFrontPage(param1:Event) : *
      {
         this.showClanFrontPage(myClanID);
      }
      
      private function onShowClanFront(param1:ShowClanFrontEvent) : *
      {
         this.showClanFrontPage(param1.clanID);
      }
      
      private function showClanFrontPage(param1:Number) : *
      {
         this.clanFrontPageScreen = new ClanFrontPage(param1);
         addChild(this.clanFrontPageScreen);
         this.clanFrontPageScreen.addEventListener("returnClicked",this.closeClanFrontPage);
      }
      
      private function closeClanFrontPage(param1:Event) : *
      {
         removeChild(this.clanFrontPageScreen);
         this.clanFrontPageScreen = null;
      }
   }
}

