// Readable reference copy - original obfuscated name: §_-bS§.§_-5E§
package mainmenu
{
   import caurina_transitions.Tweener;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.net.SharedObject;
   import flash.text.TextField;
   import flash.utils.getTimer;
   import ui.SurvivalScoreBox;
   import ui.PlayerCountGraph;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1358")]
   public class MainMenu extends MovieClip
   {
      
      public static var survivalBoxRefreshMs:Number = 60000;
      
      public var playerCountGraph:PlayerCountGraph;
      
      public var survivalScoreBox:SurvivalScoreBox;
      
      public var menuPanel:MovieClip;
      
      public var menuInfoText:TextField;
      
      public var playerInfoCard:PlayerInfoCard;
      
      private var levelIconBitmap:Bitmap;
      
      private var avatarGraphic:ChampionGraphic;
      
      private var mainDocument:GunGameMain;
      
      private var joinGameButton:MainMenuButton;
      
      private var startGameButton:MainMenuButton;
      
      private var updateNewsButton:MainMenuButton;
      
      private var unlocksButton:MainMenuButton;
      
      private var tutorialButton:MainMenuButton;
      
      private var settingsButton:MainMenuButton;
      
      private var clanCenterButton:MainMenuButton;
      
      private var signOutButton:MainMenuTextButton;
      
      private var registerButton:RegisterButton;
      
      private var accountNoticeClip:LoggedInBadgeClip;
      
      private var isSurvivalBoxShown:Boolean = false;
      
      private var menuCreatedTime:Number;
      
      public function MainMenu(param1:GunGameMain)
      {
         super();
         this.mainDocument = param1;
         this.tutorialButton = new MainMenuButton("Tutorial",-15);
         this.tutorialButton.x = 35;
         this.tutorialButton.y = 61;
         this.menuPanel.addChild(this.tutorialButton);
         this.joinGameButton = new MainMenuButton("Join Game");
         this.joinGameButton.x = 35;
         this.joinGameButton.y = 111;
         this.menuPanel.addChild(this.joinGameButton);
         this.startGameButton = new MainMenuButton("Start Game");
         this.startGameButton.x = 35;
         this.startGameButton.y = 161;
         this.menuPanel.addChild(this.startGameButton);
         this.clanCenterButton = new MainMenuButton("Clan Center",0);
         this.clanCenterButton.x = 35;
         this.clanCenterButton.y = 211;
         this.menuPanel.addChild(this.clanCenterButton);
         this.settingsButton = new MainMenuButton("Settings",-20);
         this.settingsButton.x = 35;
         this.settingsButton.y = 261;
         this.menuPanel.addChild(this.settingsButton);
         this.updateNewsButton = new MainMenuButton("Update News",-30);
         this.updateNewsButton.x = 35;
         this.updateNewsButton.y = 311;
         this.menuPanel.addChild(this.updateNewsButton);
         this.unlocksButton = new MainMenuButton("Unlocks",-35);
         this.unlocksButton.x = 35;
         this.unlocksButton.y = 361;
         this.menuPanel.addChild(this.unlocksButton);
         this.signOutButton = new MainMenuTextButton("Sign Out");
         this.signOutButton.x = 84;
         this.signOutButton.y = 411;
         this.menuPanel.addChild(this.signOutButton);
         this.joinGameButton.addEventListener(MouseEvent.CLICK,this.joinClicked);
         this.startGameButton.addEventListener(MouseEvent.CLICK,this.createClicked);
         this.unlocksButton.addEventListener(MouseEvent.CLICK,this.customiseClicked);
         this.updateNewsButton.addEventListener(MouseEvent.CLICK,this.newsClicked);
         this.signOutButton.addEventListener(MouseEvent.CLICK,this.backClicked);
         this.tutorialButton.addEventListener(MouseEvent.CLICK,this.tutorialClicked);
         this.settingsButton.addEventListener(MouseEvent.CLICK,this.settingsClicked);
         this.menuPanel.returnbutton.addEventListener(MouseEvent.CLICK,this.returnClicked);
         this.clanCenterButton.addEventListener(MouseEvent.CLICK,this.clanClicked);
         this.createRegisterButton();
         this.registerButton.addEventListener(MouseEvent.CLICK,this.registerClicked);
         this.updatePlayerInfo();
         this.updateForGameState();
         var _loc2_:SharedObject = SharedObject.getLocal("gungame/lastnews","/");
         if(!_loc2_.data.lastid || _loc2_.data.lastid != GunGameMain.latestNewsID)
         {
            this.menuPanel.newsnotifier.visible = true;
         }
         else
         {
            this.menuPanel.newsnotifier.visible = false;
         }
         this.tabChildren = false;
         this.survivalScoreBox.button.addEventListener(MouseEvent.CLICK,this.onSurvivalBoxToggle);
         this.menuCreatedTime = getTimer();
      }
      
      private function onSurvivalBoxToggle(param1:MouseEvent) : *
      {
         var hide1Complete:Function;
         var show1Complete:Function;
         var me:MouseEvent = param1;
         Tweener.removeTweens(this.survivalScoreBox);
         if(this.isSurvivalBoxShown)
         {
            hide1Complete = function():*
            {
               var _temp_1:* = survivalScoreBox;
               survivalScoreBox.scaleY = 1;
               _temp_1.scaleX = 1;
               survivalScoreBox.alpha = 1;
               survivalScoreBox.x = 135;
               survivalScoreBox.y = 760;
               Tweener.addTween(survivalScoreBox,{
                  "y":720,
                  "time":0.3,
                  "transition":"easeInOutBack"
               });
            };
            this.isSurvivalBoxShown = false;
            Tweener.addTween(this.survivalScoreBox,{
               "alpha":0,
               "scaleX":0.5,
               "scaleY":0.5,
               "time":0.5,
               "transition":"easeInOutBack",
               "onComplete":hide1Complete
            });
         }
         else
         {
            show1Complete = function():*
            {
               survivalScoreBox.x = 135;
               survivalScoreBox.y = 295;
               var _temp_1:* = survivalScoreBox;
               survivalScoreBox.scaleY = 0.5;
               _temp_1.scaleX = 0.5;
               survivalScoreBox.alpha = 0;
               Tweener.addTween(survivalScoreBox,{
                  "alpha":1,
                  "scaleX":1,
                  "scaleY":1,
                  "time":0.3,
                  "transition":"easeInOutBack"
               });
            };
            this.isSurvivalBoxShown = true;
            Tweener.addTween(this.survivalScoreBox,{
               "y":760,
               "time":0.3,
               "transition":"easeInOutBack",
               "onComplete":show1Complete
            });
            if(getTimer() > this.menuCreatedTime + survivalBoxRefreshMs)
            {
               this.survivalScoreBox.loadWeeklySurvivalScores();
            }
         }
      }
      
      private function createRegisterButton() : *
      {
         this.registerButton = new RegisterButton();
         this.registerButton.x = 8;
         this.registerButton.y = 6;
         addChild(this.registerButton);
      }
      
      public function show() : *
      {
         this.visible = true;
         this.alpha = 0;
         Tweener.addTween(this,{
            "alpha":1,
            "time":0.15,
            "transition":"linear"
         });
         this.updatePlayerInfo();
         this.updateForGameState();
         ++GunGameMain.openWindowCount;
         if(this.mainDocument.gameSession)
         {
            this.changeToMinimal();
         }
         else
         {
            this.changeToNormal();
         }
         if(this.playerCountGraph.lastGraphUpdateTime != 0 && this.playerCountGraph.lastGraphUpdateTime < getTimer() - 1800000)
         {
            this.playerCountGraph.loadPlayerCountHistory();
         }
         if(this.isSurvivalBoxShown && getTimer() > this.menuCreatedTime + survivalBoxRefreshMs)
         {
            this.survivalScoreBox.loadWeeklySurvivalScores();
         }
      }
      
      private function changeToMinimal() : *
      {
         this.playerInfoCard.visible = false;
         this.playerCountGraph.visible = false;
         if(!GunGameMain.localPlayerAccount.loggedIn)
         {
            this.registerButton.visible = true;
            if(this.accountNoticeClip)
            {
               this.accountNoticeClip.y = 55;
            }
         }
         else
         {
            this.registerButton.visible = false;
            if(this.accountNoticeClip)
            {
               this.accountNoticeClip.y = 8;
            }
         }
         if(this.accountNoticeClip)
         {
            this.accountNoticeClip.visible = false;
         }
         this.survivalScoreBox.visible = false;
         this.menuInfoText.visible = false;
      }
      
      private function changeToNormal() : *
      {
         this.playerInfoCard.visible = true;
         this.playerCountGraph.visible = true;
         if(!GunGameMain.localPlayerAccount.loggedIn)
         {
            this.registerButton.visible = true;
            if(this.accountNoticeClip)
            {
               this.accountNoticeClip.y = 55;
            }
         }
         else
         {
            this.registerButton.visible = false;
            if(this.accountNoticeClip)
            {
               this.accountNoticeClip.y = 8;
            }
         }
         if(this.accountNoticeClip)
         {
            this.accountNoticeClip.visible = true;
         }
         this.survivalScoreBox.visible = true;
         this.menuInfoText.visible = true;
      }
      
      public function hide() : *
      {
         this.visible = false;
         --GunGameMain.openWindowCount;
      }
      
      public function fadeOutAndHide() : *
      {
         var tweenComplete:Function = null;
         tweenComplete = function():*
         {
            this.alpha = 1;
            this.visible = false;
         };
         Tweener.addTween(this,{
            "alpha":0,
            "time":0.4,
            "transition":"linear",
            "onComplete":tweenComplete
         });
         --GunGameMain.openWindowCount;
      }
      
      public function updatePlayerInfo() : *
      {
         this.playerInfoCard.updatePlayerInfo(GunGameMain.localPlayerAccount.userName,GunGameMain.localPlayerAccount.playerStats.level,GunGameMain.localPlayerAccount.playerStats.clanName,GunGameMain.localPlayerAccount.playerStats.currentSetup,GunGameMain.localPlayerAccount.playerStats.secondaryCurrency);
      }
      
      public function hideRegisterButton() : *
      {
         this.registerButton.visible = false;
      }
      
      private function newsClicked(param1:MouseEvent) : *
      {
         this.menuPanel.newsnotifier.visible = false;
         dispatchEvent(new Event("newsClicked",true));
         GunGameMain.statTracker.trackMilestone("News clicked");
      }
      
      private function joinClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("joinClicked",true));
         GunGameMain.statTracker.trackMilestone("Join game clicked");
      }
      
      private function createClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("createClicked",true));
         GunGameMain.statTracker.trackMilestone("Create game clicked");
      }
      
      private function backClicked(param1:MouseEvent) : *
      {
         if(this.mainDocument.gameSession)
         {
            dispatchEvent(new Event("quitClicked",true));
            GunGameMain.statTracker.trackMilestone("Quit game clicked");
         }
         else
         {
            dispatchEvent(new Event("logoutClicked",true));
            GunGameMain.statTracker.trackMilestone("Logout clicked");
         }
      }
      
      private function returnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("returnClicked",true));
      }
      
      private function registerClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("registerClicked",true));
         GunGameMain.statTracker.trackMilestone("Register clicked");
      }
      
      private function customiseClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("customiseClicked",true));
         GunGameMain.statTracker.trackMilestone("Customise clicked");
      }
      
      private function tutorialClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("tutorialClicked",true));
         GunGameMain.statTracker.trackMilestone("Tutorial clicked");
      }
      
      private function settingsClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("settingsClicked",true));
         GunGameMain.statTracker.trackMilestone("Tutorial clicked");
      }
      
      private function clanClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("clanClicked",true));
      }
      
      private function onUnusedMenuClick(param1:MouseEvent) : *
      {
      }
      
      public function onSubmenuClosed() : *
      {
      }
      
      public function updateForGameState() : *
      {
         if(this.mainDocument.gameSession)
         {
            this.changeToMinimal();
            this.menuPanel.returnbutton.ungrey();
            this.menuPanel.returnbutton.mouseEnabled = true;
            this.signOutButton.updateText("Quit Game");
         }
         else
         {
            this.changeToNormal();
            this.menuPanel.returnbutton.grey();
            this.menuPanel.returnbutton.mouseEnabled = false;
            this.signOutButton.updateText("Sign Out");
         }
      }
      
      public function setMenuInteractive(param1:Boolean) : *
      {
         this.mouseChildren = param1;
         this.menuPanel.mouseChildren = param1;
      }
      
      public function hideActual(param1:Number) : *
      {
         Tweener.addTween(this.menuPanel,{
            "alpha":0,
            "time":param1,
            "transition":"linear"
         });
         this.menuPanel.mouseChildren = false;
      }
      
      public function showActual(param1:Number) : *
      {
         Tweener.addTween(this.menuPanel,{
            "alpha":1,
            "time":0.3,
            "delay":param1,
            "transition":"linear"
         });
         this.menuPanel.mouseChildren = true;
      }
   }
}

