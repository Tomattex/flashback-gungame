// Readable reference copy - original obfuscated name: §_-7V§.§_-UT§
package clans
{
   import emblems.EmblemData;
   import emblems.EmblemView;
   import mainmenu.CloseButton;
   import dialogs.MessageBox;
   import network.RoomListCellRenderer;
   import events.*;
   import fl.controls.DataGrid;
   import fl.data.DataProvider;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2127")]
   public class ClanMainMenu extends MovieClip
   {
      
      public var inviteacceptbutton:MenuButton;
      
      public var myclanbutton:MenuButton;
      
      public var myclantag:TextField;
      
      public var invitedeclinebutton:MenuButton;
      
      public var foundClanButton:MenuButton;
      
      public var myclanname:TextField;
      
      public var nextbutton:SimpleButton;
      
      public var previousPageButton:SimpleButton;
      
      public var noinvitestext:TextField;
      
      public var inviteinfobutton:MenuButton;
      
      public var invitelist:DataGrid;
      
      public var returnbutton:CloseButton;
      
      private var _clanID:Number;
      
      private var textFormat1:TextFormat = new TextFormat();
      
      private var selectedInviteClanID:Number;
      
      private var topClanTiles:Array;
      
      private var _myClanEmblem:EmblemView;
      
      private var mainMenuAlertBox:MessageBox;
      
      private var topClansOffset:Number = 0;
      
      public function ClanMainMenu()
      {
         super();
         this.textFormat1.size = 11;
         this.textFormat1.color = 16777215;
         this.textFormat1.bold = true;
         this.textFormat1.font = "nevis";
         this.topClanTiles = new Array();
         this.getData();
         this.foundClanButton.addEventListener(MouseEvent.CLICK,this.onFoundClanClicked);
         this.myclanbutton.addEventListener(MouseEvent.CLICK,this.onMyClanClicked);
         this.tabChildren = false;
         this.tabEnabled = false;
         this.returnbutton.addEventListener(MouseEvent.CLICK,this.returnClicked);
         this.invitelist.addEventListener(Event.CHANGE,this.onInviteListChange);
         this.inviteinfobutton.addEventListener(MouseEvent.CLICK,this.onInviteButtonClicked);
         this.invitedeclinebutton.addEventListener(MouseEvent.CLICK,this.onInviteButtonClicked);
         this.inviteacceptbutton.addEventListener(MouseEvent.CLICK,this.onInviteButtonClicked);
         this._myClanEmblem = new EmblemView(new EmblemData());
         addChild(this._myClanEmblem);
         var _temp_1:* = this._myClanEmblem;
         this._myClanEmblem.scaleY = 0.33;
         _temp_1.scaleX = 0.33;
         this._myClanEmblem.x = -303;
         this._myClanEmblem.y = -146;
         this.nextbutton.addEventListener(MouseEvent.CLICK,this.onTopClansPageClicked);
         this.previousPageButton.addEventListener(MouseEvent.CLICK,this.onTopClansPageClicked);
         this.previousPageButton.visible = false;
         setChildIndex(this.myclanbutton,this.numChildren - 1);
      }
      
      private function onTopClansPageClicked(param1:MouseEvent) : *
      {
         SoundManager.playSound(SoundButtonClick);
         if(param1.target.name == "nextbutton")
         {
            this.topClansOffset += 9;
         }
         else
         {
            this.topClansOffset -= 9;
            if(this.topClansOffset < 0)
            {
               this.topClansOffset = 0;
            }
            this.nextbutton.visible = true;
         }
         if(this.topClansOffset == 0)
         {
            this.previousPageButton.visible = false;
         }
         else
         {
            this.previousPageButton.visible = true;
         }
         this.wipeTopClans();
         this.loadTopClans(this.topClansOffset);
      }
      
      public function reloadData() : *
      {
         this.myclanname.text = "";
         this.myclantag.text = "";
         this.getData();
      }
      
      private function onInviteListChange(param1:Event) : void
      {
         this.selectedInviteClanID = param1.target.selectedItem.clanid;
      }
      
      private function onInviteButtonClicked(param1:MouseEvent) : *
      {
         if(!this.selectedInviteClanID)
         {
            return;
         }
         switch(param1.target.name)
         {
            case "inviteinfobutton":
               dispatchEvent(new ShowClanFrontEvent(ShowClanFrontEvent.SHOW_FRONT,this.selectedInviteClanID));
               break;
            case "invitedeclinebutton":
               this.respondToClanInvite(this.selectedInviteClanID,false);
               break;
            case "inviteacceptbutton":
               this.respondToClanInvite(this.selectedInviteClanID,true);
         }
      }
      
      private function returnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("returnClicked"));
      }
      
      private function onFoundClanClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("switchToFoundClan"));
      }
      
      private function onMyClanClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("switchToMyClan"));
      }
      
      private function loadTopClans(param1:Number, param2:Number = 9) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var startingFrom:Number = param1;
         var amount:Number = param2;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            wipeTopClans();
            createTopClans(param1.target.data);
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 20;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.topclansstartingfrom = startingFrom;
         variables.topclanscount = amount;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function getData() : *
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
            var _loc2_:Array = null;
            var _loc3_:Object = null;
            var _loc4_:* = undefined;
            var _loc5_:DataProvider = null;
            var _loc6_:* = undefined;
            if(param1.target.data["code"] != "success")
            {
               throw new Error("ERROR! PHP Didn\'t return success, instead returned: " + param1.target.data["code"]);
            }
            if(param1.target.data["inclan"] == "no")
            {
               myclanname.text = "Not in a clan";
               myclanbutton.mouseEnabled = false;
               ClanScreen.myClanEmblemData = new EmblemData();
               ClanScreen.myClanID = 0;
               ClanScreen.myClanBio = "";
               ClanScreen.myClanStatus = "";
               ClanScreen.myClanName = "";
               ClanScreen.myClanTag = "";
               ClanScreen.myClanRank = -1;
               ClanScreen.myClanLevel = 0;
               ClanScreen.myClanXP = 0;
               GunGameMain.localPlayerAccount.playerStats.clanName = "";
               GunGameMain.localPlayerAccount.playerStats.clanTag = "";
               GunGameMain.localPlayerAccount.playerStats.clanID = 0;
               GunGameMain.localPlayerAccount.playerStats.xpClanRatio = 0;
               _myClanEmblem.updateEmblemData(ClanScreen.myClanEmblemData);
            }
            else
            {
               myclanname.text = param1.target.data["clanname"];
               myclantag.text = param1.target.data["clantag"];
               _clanID = Number(param1.target.data["clanid"]);
               ClanScreen.myClanID = _clanID;
               ClanScreen.myClanBio = ChazTools.phpUnescape(param1.target.data["clanbio"]);
               ClanScreen.myClanStatus = ChazTools.phpUnescape(param1.target.data["clanstatus"]);
               ClanScreen.myClanName = ChazTools.phpUnescape(param1.target.data["clanname"]);
               ClanScreen.myClanTag = ChazTools.phpUnescape(param1.target.data["clantag"]);
               ClanScreen.myClanRank = Number(param1.target.data["clanourrank"]);
               ClanScreen.myClanLevel = Number(param1.target.data["clanlevel"]);
               ClanScreen.myClanXP = Number(param1.target.data["clanxp"]);
               GunGameMain.localPlayerAccount.playerStats.clanName = ClanScreen.myClanName;
               GunGameMain.localPlayerAccount.playerStats.clanTag = ClanScreen.myClanTag;
               GunGameMain.localPlayerAccount.playerStats.clanID = ClanScreen.myClanID;
               GunGameMain.localPlayerAccount.playerStats.xpClanRatio = Number(param1.target.data["clanourxpratio"]);
               if(param1.target.data["clanemblemdata"] != "")
               {
                  ClanScreen.myClanEmblemData = ChazTools.databaseStringToEmblemData(param1.target.data["clanemblemdata"]);
               }
               else
               {
                  ClanScreen.myClanEmblemData = new EmblemData();
               }
               _myClanEmblem.updateEmblemData(ClanScreen.myClanEmblemData);
               myclanbutton.mouseEnabled = true;
            }
            if(Number(param1.target.data["invcount"]) == 0)
            {
               noinvitestext.visible = true;
            }
            else
            {
               noinvitestext.visible = false;
               _loc2_ = new Array();
               _loc3_ = param1.target.data;
               _loc4_ = 0;
               while(_loc4_ < param1.target.data["invcount"])
               {
                  _loc2_[_loc4_] = {
                     "clanname":_loc3_["inviteclanname" + _loc4_],
                     "clantag":_loc3_["invitetag" + _loc4_],
                     "clanid":_loc3_["inviteclanid" + _loc4_]
                  };
                  _loc4_++;
               }
               _loc5_ = new DataProvider();
               _loc6_ = 0;
               while(_loc6_ < _loc2_.length)
               {
                  _loc5_.addItem(_loc2_[_loc6_]);
                  _loc6_++;
               }
               invitelist.removeAll();
               invitelist.dataProvider = _loc5_;
               invitelist.rowHeight = 18;
               invitelist.columns = ["clanname","clantag"];
               invitelist.columns[0].width = 180;
               invitelist.showHeaders = true;
               invitelist.headerHeight = 0;
               invitelist.resizableColumns = false;
               invitelist.setStyle("cellRenderer",RoomListCellRenderer);
               invitelist.setRendererStyle("textFormat",textFormat1);
               invitelist.setStyle("fontFamily","NevisFont");
            }
            wipeTopClans();
            createTopClans(param1.target.data);
         };
         this.noinvitestext.visible = false;
         this.myclanbutton.mouseEnabled = false;
         this.invitelist.removeAll();
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 14;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function wipeTopClans() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.topClanTiles.length)
         {
            removeChild(this.topClanTiles[_loc1_]);
            this.topClanTiles[_loc1_] = null;
            _loc1_++;
         }
         this.topClanTiles = new Array();
      }
      
      private function createTopClans(param1:Object) : *
      {
         var _loc3_:EmblemData = null;
         var _loc4_:TopClanTile = null;
         var _loc2_:* = 0;
         while(_loc2_ < Number(param1["topclancount"]))
         {
            if(param1["topclanemblem" + _loc2_] != "")
            {
               _loc3_ = ChazTools.databaseStringToEmblemData(param1["topclanemblem" + _loc2_]);
            }
            else
            {
               _loc3_ = new EmblemData();
            }
            _loc4_ = new TopClanTile(Number(param1["topclanid" + _loc2_]),ChazTools.phpUnescape(param1["topclanname" + _loc2_]),ChazTools.phpUnescape(param1["topclantag" + _loc2_]),_loc3_,Number(param1["topclanlevel" + _loc2_]));
            _loc4_.x = -36 + _loc2_ % 3 * 170;
            _loc4_.y = -84 + Math.floor(_loc2_ / 3) * 130;
            addChild(_loc4_);
            _loc4_.button.addEventListener(MouseEvent.CLICK,this.onTopClanTileClicked);
            this.topClanTiles.push(_loc4_);
            _loc2_++;
         }
         if(Number(param1.topclancount) < 9)
         {
            this.nextbutton.visible = false;
         }
         else
         {
            this.nextbutton.visible = true;
         }
      }
      
      private function onTopClanTileClicked(param1:MouseEvent) : *
      {
         var _loc2_:Number = Number(param1.target.parent.id);
         dispatchEvent(new ShowClanFrontEvent(ShowClanFrontEvent.SHOW_FRONT,_loc2_));
      }
      
      private function respondToClanInvite(param1:Number, param2:Boolean) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var clanID:Number = param1;
         var accept:Boolean = param2;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            if(param1.target.data["code"] != "success")
            {
               switch(param1.target.data.code)
               {
                  case "already_in_clan":
                     showNotification("Failed","You must leave your current clan first");
                     break;
                  case "clan_full":
                     showNotification("Clan Full","This clan is full! Clans cannot have more than 50 members.");
               }
            }
            else
            {
               getData();
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         if(accept)
         {
            variables.task = 4;
         }
         else
         {
            variables.task = 15;
         }
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = clanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function showNotification(param1:String, param2:String) : *
      {
         if(this.mainMenuAlertBox)
         {
            return;
         }
         this.mainMenuAlertBox = new MessageBox(param1,param2,"Ok",false);
         addChild(this.mainMenuAlertBox);
         this.mainMenuAlertBox.x = -(this.mainMenuAlertBox.width / 2);
         this.mainMenuAlertBox.y = -(this.mainMenuAlertBox.height / 2);
         this.mainMenuAlertBox.addEventListener("buttonClicked",this.onAlertBoxClosed);
      }
      
      private function onAlertBoxClosed(param1:Event) : *
      {
         this.mainMenuAlertBox.removeEventListener("buttonClicked",this.onAlertBoxClosed);
         removeChild(this.mainMenuAlertBox);
         this.mainMenuAlertBox = null;
      }
   }
}

