// Readable reference copy - original obfuscated name: §_-hn§.§_-Mf§
package network
{
   import levels.LevelDataRaw;
   import adobe_crypto.MD5;
   import events.BeamEvent;
   import events.LevelLoadedEvent;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.net.SharedObject;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.text.TextFormat;
   import ui.ConnectingWindow;
   import ui.PasswordEntry;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1205")]
   public class RoomBrowser extends MovieClip
   {
      
      public static var roomListColumnWidths:Array = [278,98,75,75,65,16,90];
      
      public var createTabButton:SimpleButton;
      
      public var joinTabButton:SimpleButton;
      
      public var createwindow:MovieClip;
      
      public var joinwindow:MovieClip;
      
      public var bgPanel:MovieClip;
      
      private var destinationRoomAddress:String;
      
      private var destinationRoomPassword:String;
      
      private var destinationRoomID:*;
      
      private var hideFull:Boolean = false;
      
      private var hidePassword:Boolean = false;
      
      private var totalPlayersOnline:Number;
      
      private var selectedLevelIndex:Number = -1;
      
      private var chosenVaultLevel:LevelDataRaw;
      
      public var roomEntries:Array = new Array();
      
      private var passwordEntryWindow:*;
      
      private var connectingWindow:*;
      
      private var levelVault:LevelVault;
      
      private var _banIDList:Array;
      
      private var _sortColumn:* = "pingDist";
      
      private var _sortColumnRule1:* = 16;
      
      private var _sortColumnRule2:* = 16;
      
      internal var textFormat1:TextFormat = new TextFormat();
      
      public function RoomBrowser()
      {
         super();
         this.tabChildren = false;
         this.textFormat1.size = 13;
         this.textFormat1.color = 16777215;
         this.textFormat1.bold = true;
         this.textFormat1.font = "nevis";
         this._banIDList = new Array();
         this.createTabButton.addEventListener(MouseEvent.CLICK,this.showCreateWindow);
         this.joinTabButton.addEventListener(MouseEvent.CLICK,this.showJoinWindow);
         this.joinwindow.joinbutton.addEventListener(MouseEvent.CLICK,this.onJoinButton);
         this.joinwindow.refreshbutton.addEventListener(MouseEvent.CLICK,this.onRefreshButton);
         this.joinwindow.backbutton.addEventListener(MouseEvent.CLICK,this.onBackButton);
         this.joinwindow.hidefullbutton.button.addEventListener(MouseEvent.CLICK,this.toggleHideFull);
         this.joinwindow.hidepasswordbutton.button.addEventListener(MouseEvent.CLICK,this.toggleHidePassword);
         this.joinwindow.roomList.addEventListener(Event.CHANGE,this.itemClick);
         this.joinwindow.roomList.addEventListener(ListEvent.ITEM_ROLL_OVER,this.itemRollOver);
         this.joinwindow.namesortbutton.addEventListener(MouseEvent.CLICK,this.onSortButton);
         this.joinwindow.playerssortbutton.addEventListener(MouseEvent.CLICK,this.onSortButton);
         this.joinwindow.passwordsortbutton.addEventListener(MouseEvent.CLICK,this.onSortButton);
         BeamEvent.installSecretKey();
         this.joinwindow.pvpsortbutton.addEventListener(MouseEvent.CLICK,this.onSortButton);
         this.joinwindow.editsortbutton.addEventListener(MouseEvent.CLICK,this.onSortButton);
         this.joinwindow.distancesortbutton.addEventListener(MouseEvent.CLICK,this.onSortButton);
         this.joinwindow.pingsortbutton.addEventListener(MouseEvent.CLICK,this.onSortButton);
         this.joinwindow.nogamesfound.visible = false;
         this.createwindow.backbutton.addEventListener(MouseEvent.CLICK,this.onBackButton);
         this.createwindow.createbutton.addEventListener(MouseEvent.CLICK,this.onCreateButton);
         this.createwindow.maxplayersplus.addEventListener(MouseEvent.CLICK,this.onCreateWindowChange);
         this.createwindow.maxplayersminus.addEventListener(MouseEvent.CLICK,this.onCreateWindowChange);
         this.createwindow.levelplus.addEventListener(MouseEvent.CLICK,this.onCreateWindowChange);
         this.createwindow.levelminus.addEventListener(MouseEvent.CLICK,this.onCreateWindowChange);
         this.createwindow.maxplayerstext.addEventListener(Event.CHANGE,this.onCreateWindowChange);
         this.createwindow.roomnametext.addEventListener(Event.CHANGE,this.onCreateWindowChange);
         this.createwindow.passwordtext.addEventListener(Event.CHANGE,this.onCreateWindowChange);
         this.createwindow.loadlevelbutton.addEventListener(MouseEvent.CLICK,this.onLoadLevelButton);
         this.visible = false;
      }
      
      private function onLoadLevelButton(param1:MouseEvent = null) : *
      {
         this.levelVault = new LevelVault();
         addChild(this.levelVault);
         this.levelVault.x = 425;
         this.levelVault.y = 300;
         this.levelVault.addEventListener(LevelLoadedEvent.LEVEL_LOADED,this.onVaultLevelChosenForCreate);
         this.levelVault.addEventListener("backClicked",this.closeLevelVault);
      }
      
      private function onVaultLevelChosenForCreate(param1:LevelLoadedEvent) : *
      {
         this.chosenVaultLevel = param1.levelDataRaw;
         this.closeLevelVault();
         this.createwindow.leveltext.text = this.chosenVaultLevel.name;
      }
      
      private function closeLevelVault(param1:Event = null) : *
      {
         removeChild(this.levelVault);
         this.levelVault.removeEventListener(LevelLoadedEvent.LEVEL_LOADED,this.onVaultLevelChosenForCreate);
         this.levelVault.removeEventListener("backClicked",this.closeLevelVault);
         this.levelVault = null;
      }
      
      public function getRoomList(param1:Event = null) : void
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var e:Event = param1;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            if(checkServerReponseHash(param1) == true)
            {
               gotRoomList(param1.target.data);
            }
            else
            {
               joinwindow.nogamesfound.visible = true;
               joinwindow.nogamesfound.text = "Security failed";
            }
         };
         this.joinwindow.spinner.visible = true;
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.TEXT;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest(NetworkEngine.SCRIPTS_URL + "getrooms.php");
         request.method = URLRequestMethod.POST;
         variables = new URLVariables();
         variables.basePasswordString = NetworkEngine.basePasswordString;
         variables.ignorethis = randomShit;
         variables.version = GunGameMain.buildVersion;
         request.data = variables;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function checkServerReponseHash(param1:Event) : Boolean
      {
         var _loc4_:String = null;
         var _loc2_:String = param1.target.data;
         var _loc3_:URLVariables = new URLVariables(_loc2_);
         var _loc5_:Array = _loc2_.split("&");
         _loc5_.pop();
         _loc4_ = _loc5_.join("&");
         if(MD5.hash(_loc4_ + ChazTools.SK) != _loc3_.entirehash)
         {
            return false;
         }
         param1.target.data = _loc3_;
         return true;
      }
      
      private function refreshRoomListView() : *
      {
         if(this.hideFull)
         {
            this.joinwindow.hidefullbutton.on = true;
         }
         else
         {
            this.joinwindow.hidefullbutton.on = false;
         }
         if(this.hidePassword)
         {
            this.joinwindow.hidepasswordbutton.on = true;
         }
         else
         {
            this.joinwindow.hidepasswordbutton.on = false;
         }
         var _loc1_:DataProvider = new DataProvider();
         var _loc2_:* = 0;
         while(_loc2_ < this.roomEntries.length)
         {
            if((Number(this.roomEntries[_loc2_].Players) < Number(this.roomEntries[_loc2_].MaxPlayers) || this.hideFull == false) && (this.roomEntries[_loc2_].Password == "No" || this.hidePassword == false))
            {
               _loc1_.addItem(this.roomEntries[_loc2_]);
            }
            _loc2_++;
         }
         this.joinwindow.roomList.removeAll();
         this.joinwindow.roomList.dataProvider = _loc1_;
         this.joinwindow.roomList.rowHeight = 22;
         this.joinwindow.roomList.columns = ["Roomname","PlayersString","Password","pvp","edit","country","Distancekm","ping"];
         this.joinwindow.roomList.columns[0].width = 278;
         this.joinwindow.roomList.columns[1].width = 80;
         this.joinwindow.roomList.columns[2].width = 80;
         this.joinwindow.roomList.columns[3].width = 90;
         this.joinwindow.roomList.columns[4].width = 80;
         this.joinwindow.roomList.columns[5].width = 16;
         this.joinwindow.roomList.columns[6].width = 70;
         this.joinwindow.roomList.columns[6].sortOptions = Array.NUMERIC;
         this.joinwindow.roomList.sortItemsOn(this._sortColumn,this._sortColumnRule1 | this._sortColumnRule2);
         this.joinwindow.roomList.showHeaders = true;
         this.joinwindow.roomList.headerHeight = 0;
         this.joinwindow.roomList.resizableColumns = false;
         this.joinwindow.roomList.setStyle("cellRenderer",RoomListCellRenderer);
         this.joinwindow.roomList.setRendererStyle("textFormat",this.textFormat1);
         this.joinwindow.roomList.setStyle("fontFamily","NevisFont");
         if(this.roomEntries.length >= 1)
         {
            this.joinwindow.nogamesfound.visible = false;
         }
         else
         {
            this.joinwindow.nogamesfound.visible = true;
         }
      }
      
      public function showCreateWindow(param1:MouseEvent = null) : *
      {
         this.joinwindow.visible = false;
         this.createwindow.visible = true;
         if(this.createwindow.roomnametext.text == "")
         {
            this.createwindow.roomnametext.text = GunGameMain.localPlayerAccount.userName + "\'s game";
         }
         if(this.createwindow.leveltext.text == "")
         {
            this.createwindow.leveltext.text = "Blank";
         }
         this.createwindow.maxplayerstext.restrict = "0-9";
         this.onShowCreateWindowStub();
      }
      
      public function showJoinWindow(param1:MouseEvent = null) : *
      {
         this.joinwindow.visible = true;
         this.createwindow.visible = false;
      }
      
      private function onJoinButton(param1:MouseEvent = null) : *
      {
         if(this.destinationRoomAddress)
         {
            if(!this.destinationRoomPassword)
            {
               dispatchEvent(new JoinGameEvent(JoinGameEvent.JOIN_GAME,this.destinationRoomAddress));
            }
            else
            {
               this.showPasswordEntry();
            }
         }
      }
      
      private function onRefreshButton(param1:MouseEvent = null) : *
      {
         this.getRoomList();
         this.joinwindow.roomList.removeAll();
         this.joinwindow.nogamesfound.visible = false;
      }
      
      public function showRoomBrowser() : *
      {
         this.onRefreshButton();
         this.visible = true;
      }
      
      private function onBackButton(param1:MouseEvent = null) : *
      {
         dispatchEvent(new Event("backButtonPressed"));
      }
      
      private function toggleHideFull(param1:MouseEvent) : *
      {
         this.hideFull = !this.hideFull;
         this.refreshRoomListView();
      }
      
      private function toggleHidePassword(param1:MouseEvent) : *
      {
         this.hidePassword = !this.hidePassword;
         this.refreshRoomListView();
      }
      
      private function itemClick(param1:Event) : void
      {
         this.destinationRoomAddress = param1.target.selectedItem.Address;
         this.destinationRoomPassword = param1.target.selectedItem.PasswordString;
         this.destinationRoomID = param1.target.selectedItem.id;
      }
      
      private function itemRollOver(param1:Event) : *
      {
         SoundManager.playSound(SoundRollOverTick);
      }
      
      private function onSortButton(param1:MouseEvent) : *
      {
         var _loc2_:String = this._sortColumn;
         switch(param1.target.name)
         {
            case "namesortbutton":
               this._sortColumn = "Roomnamesortable";
               this._sortColumnRule1 = Array.CASEINSENSITIVE;
               this._sortColumnRule2 = Array.CASEINSENSITIVE;
               break;
            case "playerssortbutton":
               this._sortColumn = "Players";
               this._sortColumnRule1 = Array.NUMERIC;
               this._sortColumnRule1 = Array.DESCENDING;
               break;
            case "passwordsortbutton":
               this._sortColumn = "Password";
               this._sortColumnRule1 = Array.DESCENDING;
               this._sortColumnRule2 = Array.DESCENDING;
               break;
            case "pvpsortbutton":
               this._sortColumn = "pvp";
               this._sortColumnRule1 = Array.DESCENDING;
               this._sortColumnRule2 = Array.DESCENDING;
               break;
            case "editsortbutton":
               this._sortColumn = "edit";
               this._sortColumnRule1 = Array.DESCENDING;
               this._sortColumnRule2 = Array.DESCENDING;
               break;
            case "distancesortbutton":
               this._sortColumn = "Distance";
               this._sortColumnRule1 = Array.NUMERIC;
               this._sortColumnRule2 = Array.NUMERIC;
               break;
            case "pingsortbutton":
               this._sortColumn = "pingDist";
               this._sortColumnRule1 = Array.NUMERIC;
               this._sortColumnRule2 = Array.NUMERIC;
         }
         if(_loc2_ != this._sortColumn)
         {
            this.joinwindow.roomList.sortItemsOn(this._sortColumn,this._sortColumnRule1 | this._sortColumnRule2);
         }
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function onCreateButton(param1:MouseEvent) : *
      {
         if(Boolean(this.chosenVaultLevel) && this.createwindow.leveltext.text == this.chosenVaultLevel.name)
         {
            dispatchEvent(new CreateGameEvent(CreateGameEvent.CREATE_GAME,this.createwindow.roomnametext.text,this.createwindow.passwordtext.text,this.createwindow.maxplayerstext.text,"custom6969",this.chosenVaultLevel));
         }
         else
         {
            dispatchEvent(new CreateGameEvent(CreateGameEvent.CREATE_GAME,this.createwindow.roomnametext.text,this.createwindow.passwordtext.text,this.createwindow.maxplayerstext.text,this.createwindow.leveltext.text));
         }
      }
      
      private function showPasswordEntry() : *
      {
         this.passwordEntryWindow = addChild(new PasswordEntry());
         this.passwordEntryWindow.continuebutton.addEventListener(MouseEvent.CLICK,this.checkRoomPassword);
         this.passwordEntryWindow.backbutton.addEventListener(MouseEvent.CLICK,this.closePasswordEntry);
      }
      
      public function showConnectingWindow() : *
      {
         this.connectingWindow = addChild(new ConnectingWindow());
         this.connectingWindow.backbutton.addEventListener(MouseEvent.CLICK,this.onConnectingBackButton);
      }
      
      public function hideConnectingWindow() : *
      {
         try
         {
            this.connectingWindow.backbutton.removeEventListener(MouseEvent.CLICK,this.onConnectingBackButton);
            removeChild(this.connectingWindow);
         }
         catch(e:Error)
         {
         }
      }
      
      public function tellUserConnectionTimedOut() : *
      {
         this.connectingWindow.statustext.text = "Connection timed out! Please try connecting to another room.";
      }
      
      public function tellUserConnectionEstablished() : *
      {
         this.connectingWindow.statustext.text = "Connection established! Receiving game data...";
      }
      
      public function tellUserConnectionRefused() : *
      {
         this.connectingWindow.statustext.text = "Connection refused. The room may be full.";
      }
      
      public function tellUserKicked() : *
      {
         this.connectingWindow.statustext.text = "You\'ve been kicked from this room.";
      }
      
      public function tellUserCreatingGame() : *
      {
         this.connectingWindow.biggertext.text = "Creating game...";
         this.connectingWindow.statustext.text = "Connecting to server";
      }
      
      public function tellUserConnectionFailed() : *
      {
         this.connectingWindow.biggertext.text = "Connection failed";
         this.connectingWindow.statustext.text = "Opening port 1935 may fix this problem.";
      }
      
      private function onConnectingBackButton(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("cancelJoinAttempt"));
      }
      
      private function checkRoomPassword(param1:MouseEvent) : *
      {
         if(MD5.hash(this.passwordEntryWindow.passwordtext.text + "blah") == this.destinationRoomPassword)
         {
            this.closePasswordEntry();
            dispatchEvent(new JoinGameEvent(JoinGameEvent.JOIN_GAME,this.destinationRoomAddress));
         }
         else
         {
            this.passwordEntryWindow.passwordlabel.text = "Password incorrect!";
         }
      }
      
      internal function closePasswordEntry(param1:MouseEvent = null) : *
      {
         this.passwordEntryWindow.continuebutton.removeEventListener(MouseEvent.CLICK,this.checkRoomPassword);
         this.passwordEntryWindow.backbutton.removeEventListener(MouseEvent.CLICK,this.closePasswordEntry);
         removeChild(this.passwordEntryWindow);
         this.passwordEntryWindow = null;
         stage.focus = GunGameMain.focusTool;
      }
      
      private function formatPingHtml(param1:String) : String
      {
         var _loc2_:Number = Number(param1);
         if(_loc2_ == 0)
         {
            return "<font color=\'#afff2f\'>" + "---" + "</font>";
         }
         if(_loc2_ < 130)
         {
            return "<font color=\'#76ff2c\'>" + param1 + "</font>";
         }
         if(_loc2_ < 200)
         {
            return "<font color=\'#cdff34\'>" + param1 + "</font>";
         }
         if(_loc2_ < 280)
         {
            return "<font color=\'#ffcb4e\'>" + param1 + "</font>";
         }
         if(_loc2_ < 350)
         {
            return "<font color=\'#ff803b\'>" + param1 + "</font>";
         }
         return "<font color=\'#ff4b38\'>" + param1 + "</font>";
      }
      
      public function gotRoomList(param1:Object) : *
      {
         var distance:Number = NaN;
         var i:uint = 0;
         var responseData:Object = param1;
         var beenBanned:Function = function(param1:String):*
         {
            var _loc2_:* = 0;
            while(_loc2_ < _banIDList.length)
            {
               if(_banIDList[_loc2_] == param1)
               {
                  return true;
               }
               _loc2_++;
            }
            return false;
         };
         var getPingDist:Function = function(param1:Number, param2:Number):Number
         {
            if(param1 == 0)
            {
               param1 = 235;
            }
            return param1 + param2 / 6000 * 100;
         };
         var getAlreadyConnected:Function = function(param1:String):*
         {
            if(GameSession.networkEngine)
            {
               if(param1 == GameSession.networkEngine.myPeerID || param1 == GameSession.networkEngine.farPeerID)
               {
                  return true;
               }
            }
            return false;
         };
         var getPvpFormat:Function = function(param1:String, param2:String):String
         {
            if(param2 == "")
            {
               if(param1 == "1")
               {
                  return "<font color=\'#afff2f\'>PVP</font>";
               }
               return "<font color=\'#ff6038\'>PVP</font>";
            }
            if(param1 == "1")
            {
               return "<font color=\'#afff2f\'>" + param2 + "</font>";
            }
            return "<font color=\'#ff6038\'>Off</font>";
         };
         this.joinwindow.spinner.visible = false;
         if(responseData.cant == 0)
         {
            this.roomEntries = [];
            this.joinwindow.nogamesfound.visible = true;
         }
         else
         {
            this.roomEntries = [];
            i = 0;
            while(i < responseData.cant)
            {
               if(beenBanned(responseData["address" + i]))
               {
                  responseData["roomname" + i] = "<font color=\'#ff6038\'>" + responseData["roomname" + i] + "</font>";
               }
               distance = this.getLatLngDistance(GunGameMain.nearLatitude,GunGameMain.nearLongitude,responseData["latitude" + i],responseData["longitude" + i],false);
               this.roomEntries[i] = {
                  "id":responseData["id" + i],
                  "Roomname":responseData["roomname" + i],
                  "Roomnamesortable":responseData["roomname" + i].toLowerCase(),
                  "PlayersString":responseData["players" + i] + "/" + responseData["maxplayers" + i],
                  "Players":responseData["players" + i],
                  "MaxPlayers":responseData["maxplayers" + i],
                  "Distance":distance,
                  "Distancekm":distance + "km",
                  "Address":responseData["address" + i],
                  "Password":(responseData["password" + i] == "" ? "No" : "Yes"),
                  "PasswordString":responseData["password" + i],
                  "Version":responseData["version" + i],
                  "PlayerID":responseData["playerid" + i],
                  "friends":false,
                  "pvp":getPvpFormat(responseData["pvp" + i],responseData["gamemode" + i]),
                  "edit":(responseData["edit" + i] == "0" ? "<font color=\'#ff6038\'>Edit</font>" : "<font color=\'#afff2f\'>Edit</font>"),
                  "ping":this.formatPingHtml(responseData["ping" + i]),
                  "pingDist":getPingDist(Number(responseData["ping" + i]),distance),
                  "alreadyConnected":getAlreadyConnected(responseData["address" + i]),
                  "country":"iso:" + responseData["country" + i]
               };
               this.totalPlayersOnline += int(responseData["players" + i]);
               i++;
            }
            this.joinwindow.nogamesfound.visible = false;
         }
         this.refreshRoomListView();
      }
      
      private function getLatLngDistance(param1:Number, param2:Number, param3:Number, param4:Number, param5:Boolean = true) : Number
      {
         var _loc6_:Number = Math.PI / 180;
         param1 *= _loc6_;
         param2 *= _loc6_;
         param3 *= _loc6_;
         param4 *= _loc6_;
         var _loc8_:Number = param3 - param1;
         var _loc9_:Number = param4 - param2;
         var _loc10_:Number = Math.sin(_loc8_ / 2) * Math.sin(_loc8_ / 2) + Math.cos(param1) * Math.cos(param3) * Math.sin(_loc9_ / 2) * Math.sin(_loc9_ / 2);
         var _loc11_:Number = 2 * Math.atan2(Math.sqrt(_loc10_),Math.sqrt(1 - _loc10_));
         var _loc12_:Number = 6372.797 * _loc11_;
         return Math.round(param5 ? _loc12_ * 0.621371192 : _loc12_);
      }
      
      private function onCreateWindowChange(param1:Event) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:SharedObject = null;
         var _loc4_:Array = null;
         var _loc5_:String = null;
         if(param1.target.name == "maxplayersplus")
         {
            _loc2_ = Math.min(99,Math.max(1,Number(this.createwindow.maxplayerstext.text) + 1));
            this.createwindow.maxplayerstext.text = String(_loc2_);
         }
         else if(param1.target.name == "maxplayersminus")
         {
            _loc2_ = Math.min(99,Math.max(1,Number(this.createwindow.maxplayerstext.text) - 1));
            this.createwindow.maxplayerstext.text = String(_loc2_);
         }
         else if(param1.target.name == "levelplus")
         {
            _loc3_ = SharedObject.getLocal("gungame/levels4","/");
            _loc4_ = ["CTF Facing Castles","Blank","LargeOpen","CTF Turbine","CTF Valley","CTF Cavern","UFO"];
            for(_loc5_ in _loc3_.data)
            {
               _loc4_.push(_loc5_);
            }
            if(++this.selectedLevelIndex == _loc4_.length)
            {
               this.selectedLevelIndex = 0;
            }
            this.createwindow.leveltext.text = _loc4_[this.selectedLevelIndex];
         }
         else if(param1.target.name == "levelminus")
         {
            _loc3_ = SharedObject.getLocal("gungame/levels4","/");
            _loc4_ = ["CTF Facing Castles","Blank","LargeOpen","CTF Turbine","CTF Valley","CTF Cavern","UFO"];
            for(_loc5_ in _loc3_.data)
            {
               _loc4_.push(_loc5_);
            }
            if(--this.selectedLevelIndex < 0)
            {
               this.selectedLevelIndex = _loc4_.length - 1;
            }
            this.createwindow.leveltext.text = _loc4_[this.selectedLevelIndex];
         }
      }
      
      private function onShowCreateWindowStub() : *
      {
      }
      
      private function loaderIOErrorHandler(param1:Event) : void
      {
      }
      
      public function addToRoomBanList(param1:String) : *
      {
         this._banIDList.push(param1);
      }
   }
}

