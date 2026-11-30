// Readable reference copy - original obfuscated name: §_-7V§.§_-Ih§
package clans
{
   import emblems.EmblemView;
   import emblems.EmblemEditorEvent;
   import emblems.EmblemEditor;
   import mainmenu.CloseButton;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2070")]
   public class MyClanScreen extends MovieClip
   {
      
      public var manageMembersPanel:ClanManageMembersPanel;
      
      public var invitePlayerPanel:ClanInvitePanel;
      
      public var managemembersbutton:MenuButton;
      
      public var invitebutton:MenuButton;
      
      public var xpContributionPanel:XPContributionPanel;
      
      public var newsfeed:ClanNewsFeed;
      
      public var clanLevelXPText:TextField;
      
      public var officerOnlyLabel4:TextField;
      
      public var myClanUnusedText1:TextField;
      
      public var clanstatus:TextField;
      
      public var newsfeedbutton:MenuButton;
      
      public var setClanBioPanel:SetClanBioPanel;
      
      public var clantag:TextField;
      
      public var officerOnlyLabel2:TextField;
      
      public var newsfeedlabel:TextField;
      
      public var setclanstatusbutton:MenuButton;
      
      public var setclanbiobutton:MenuButton;
      
      public var clanRankText:TextField;
      
      public var reviewapplicationsbutton:MenuButton;
      
      public var emblembutton:MenuButton;
      
      public var leaveclan:LeaveClanPanel;
      
      public var leaveclanbutton:MenuButton;
      
      public var frontpagebutton:MenuButton;
      
      public var leaveclanlabel:TextField;
      
      public var myClanUnusedText2:TextField;
      
      public var officerOnlyLabel1:TextField;
      
      public var setClanStatusPanel:SetClanStatusPanel;
      
      public var setxpcontribution:MenuButton;
      
      public var officerOnlyLabel3:TextField;
      
      public var clanname:TextField;
      
      public var applicationsPanel:ClanApplicationsPanel;
      
      public var returnbutton:CloseButton;
      
      private var currentClanPanel:*;
      
      private var emblemEditor:EmblemEditor;
      
      private var _emblem:EmblemView;
      
      public function MyClanScreen()
      {
         var xpNextLevel:Function;
         super();
         xpNextLevel = function():*
         {
            return Math.pow((ClanScreen.myClanLevel + 1) * 15,2);
         };
         this.returnbutton.addEventListener(MouseEvent.CLICK,this.returnClicked);
         this.newsfeedbutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
         this.frontpagebutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
         this.leaveclanbutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
         this.setxpcontribution.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
         this.managemembersbutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
         if(ClanScreen.myClanRank > 0)
         {
            this.reviewapplicationsbutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
            this.invitebutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
            this.setclanbiobutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
            this.emblembutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
            this.setclanstatusbutton.addEventListener(MouseEvent.CLICK,this.onMyClanMenuClicked);
         }
         else
         {
            this.officerOnlyLabel1.alpha = 0.2;
            this.officerOnlyLabel2.alpha = 0.2;
            this.officerOnlyLabel3.alpha = 0.2;
            this.officerOnlyLabel4.alpha = 0.2;
            this.reviewapplicationsbutton.mouseEnabled = false;
            this.invitebutton.mouseEnabled = false;
            this.setclanbiobutton.mouseEnabled = false;
            this.setclanstatusbutton.mouseEnabled = false;
            this.emblembutton.mouseEnabled = false;
         }
         switch(ClanScreen.myClanRank)
         {
            case 0:
               this.clanRankText.text = "Rank: Member";
               break;
            case 1:
               this.clanRankText.text = "Rank: High Command";
               break;
            case 2:
               this.clanRankText.text = "Rank: Founder";
         }
         this.applicationsPanel.visible = false;
         this.invitePlayerPanel.visible = false;
         this.manageMembersPanel.visible = false;
         this.newsfeed.visible = false;
         this.setClanBioPanel.visible = false;
         this.leaveclan.visible = false;
         this.setClanStatusPanel.visible = false;
         this.xpContributionPanel.visible = false;
         this.showClanPanel(this.newsfeed);
         this.clanname.text = ClanScreen.myClanName;
         this.clantag.text = ClanScreen.myClanTag;
         this.clanstatus.text = ClanScreen.myClanStatus;
         this.clanLevelXPText.text = ClanScreen.myClanLevel + "\n" + ClanScreen.myClanXP + "/" + xpNextLevel();
         this._emblem = new EmblemView(ClanScreen.myClanEmblemData);
         this._emblem.x = -367;
         this._emblem.y = -245;
         this._emblem.scaleX = this._emblem.scaleY = 0.5;
         addChild(this._emblem);
         this._emblem.mouseEnabled = false;
         this._emblem.draw();
         setChildIndex(this.emblembutton,this.numChildren - 1);
         this.tabChildren = false;
         this.tabEnabled = false;
      }
      
      private function returnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("returnClicked"));
      }
      
      private function showClanPanel(param1:MovieClip) : *
      {
         if(this.currentClanPanel)
         {
            this.currentClanPanel.visible = false;
         }
         param1.visible = true;
         this.currentClanPanel = param1;
      }
      
      private function openEmblemEditor() : *
      {
         this.emblemEditor = new EmblemEditor(ClanScreen.myClanEmblemData,ClanScreen.myClanLevel);
         this.emblemEditor.x = -412;
         this.emblemEditor.y = -274;
         addChild(this.emblemEditor);
         this.emblemEditor.addEventListener(EmblemEditorEvent.EMBLEM_DISCARD,this.handleEmblemDiscard);
         this.emblemEditor.addEventListener(EmblemEditorEvent.EMBLEM_SAVE,this.handleEmblemSave);
      }
      
      private function handleEmblemDiscard(param1:EmblemEditorEvent) : *
      {
         this.closeEmblemEditor();
      }
      
      private function handleEmblemSave(param1:EmblemEditorEvent) : *
      {
         ClanScreen.myClanEmblemData = param1.emblemData;
         this.closeEmblemEditor();
         this._emblem.updateEmblemData(ClanScreen.myClanEmblemData);
         this.saveClanEmblem();
      }
      
      private function closeEmblemEditor() : *
      {
         removeChild(this.emblemEditor);
         this.emblemEditor.removeEventListener(EmblemEditorEvent.EMBLEM_DISCARD,this.handleEmblemDiscard);
         this.emblemEditor.removeEventListener(EmblemEditorEvent.EMBLEM_SAVE,this.handleEmblemSave);
         this.emblemEditor = null;
      }
      
      private function onMyClanMenuClicked(param1:MouseEvent) : *
      {
         switch(param1.target.name)
         {
            case "emblembutton":
               this.openEmblemEditor();
               break;
            case "newsfeedbutton":
               this.showClanPanel(this.newsfeed);
               break;
            case "frontpagebutton":
               dispatchEvent(new Event("showOwnClanFrontPage"));
               break;
            case "reviewapplicationsbutton":
               this.showClanPanel(this.applicationsPanel);
               this.applicationsPanel.update();
               break;
            case "invitebutton":
               this.showClanPanel(this.invitePlayerPanel);
               break;
            case "managemembersbutton":
               this.showClanPanel(this.manageMembersPanel);
               this.manageMembersPanel.reloadData();
               break;
            case "setclanbiobutton":
               this.showClanPanel(this.setClanBioPanel);
               break;
            case "leaveclanbutton":
               this.showClanPanel(this.leaveclan);
               break;
            case "setclanstatusbutton":
               this.showClanPanel(this.setClanStatusPanel);
               break;
            case "setxpcontribution":
               this.showClanPanel(this.xpContributionPanel);
               this.xpContributionPanel.update();
         }
      }
      
      private function saveClanEmblem() : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            if(param1.target.data["code"] != "success")
            {
               throw new Error("ERROR! PHP Didn\'t return success, instead returned: " + param1.target.data["code"]);
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 8;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         variables.clanemblemdata = ChazTools.anythingToDatabaseString(ClanScreen.myClanEmblemData);
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

