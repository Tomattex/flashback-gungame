// Readable reference copy - original obfuscated name: §_-9i§
package
{
   import levels.LevelDataRaw;
   import network.RoomListCellRenderer;
   import fl.controls.DataGrid;
   import fl.data.DataProvider;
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
   import flash.text.TextFormat;
   import flash.utils.ByteArray;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1431")]
   public class SaveLevelWindow extends MovieClip
   {
      
      public var saveAsNewButton:MenuButton;
      
      public var backbutton:MenuButton;
      
      public var terrainDamageCheckbox:ToggleCheckbox;
      
      public var saveAsNewTick:MovieClip;
      
      public var authorsquestion:MenuButton;
      
      public var overwritetick:MovieClip;
      
      public var youtubeIDText:TextField;
      
      public var publicTick:MovieClip;
      
      public var pvpCheckbox:ToggleCheckbox;
      
      public var teamsCheckbox:ToggleCheckbox;
      
      public var editCheckbox:ToggleCheckbox;
      
      public var mapdescription:TextField;
      
      public var authorList:DataGrid;
      
      public var overwritebutton:MenuButton;
      
      public var publicToggleButton:MenuButton;
      
      public var savebutton:MenuButton;
      
      public var mapname:TextField;
      
      private var _levelDataRaw:LevelDataRaw;
      
      private var _overwrite:Boolean;
      
      private var isOpenSource:Boolean;
      
      private var isPublic:Boolean;
      
      private var _textFormat1:TextFormat = new TextFormat();
      
      public function SaveLevelWindow(param1:LevelDataRaw)
      {
         super();
         this._textFormat1.size = 13;
         this._textFormat1.color = 16777215;
         this._textFormat1.bold = true;
         this._textFormat1.font = "Arial";
         this.tabChildren = false;
         this._levelDataRaw = param1;
         this.saveAsNewButton.addEventListener(MouseEvent.CLICK,this.onOverwriteToggleClicked);
         this.overwritebutton.addEventListener(MouseEvent.CLICK,this.onOverwriteToggleClicked);
         this.backbutton.addEventListener(MouseEvent.CLICK,this.onBackClicked);
         this.savebutton.addEventListener(MouseEvent.CLICK,this.onSaveClicked);
         this.publicToggleButton.addEventListener(MouseEvent.CLICK,this.onPublicClicked);
         if(param1.name)
         {
            this.mapname.text = param1.name;
         }
         if(param1.description)
         {
            this.mapdescription.text = param1.description;
         }
         if(param1.id == 0)
         {
            this._overwrite = false;
         }
         else
         {
            this._overwrite = true;
         }
         this.isPublic = param1.isPublicMap;
         this.drawTicks();
         if(this._levelDataRaw.authorNameArray.length == 0)
         {
            this._levelDataRaw.authorNameArray[0] = GunGameMain.localPlayerAccount.userName;
            this._levelDataRaw.authorIDArray[0] = GunGameMain.localPlayerAccount.playerStats.userID;
         }
         this.populateAuthorList();
         this.initGameplayCheckboxes();
      }
      
      private function initGameplayCheckboxes() : *
      {
         this.pvpCheckbox.on = this._levelDataRaw.pvp;
         this.editCheckbox.on = this._levelDataRaw.edit;
         this.teamsCheckbox.on = this._levelDataRaw.teams;
         this.terrainDamageCheckbox.on = this._levelDataRaw.terrainDamage;
         if(this._levelDataRaw.youtubeThemeID != "null")
         {
            this.youtubeIDText.text = "YouTube ID: " + this._levelDataRaw.youtubeThemeID;
         }
      }
      
      private function onPublicClicked(param1:MouseEvent) : *
      {
         this.isPublic = !this.isPublic;
         this.drawTicks();
      }
      
      private function populateAuthorList() : *
      {
         var _loc1_:DataProvider = new DataProvider();
         var _loc2_:* = 0;
         while(_loc2_ < this._levelDataRaw.authorIDArray.length)
         {
            _loc1_.addItem({
               "id":this._levelDataRaw.authorIDArray[_loc2_],
               "name":this._levelDataRaw.authorNameArray[_loc2_]
            });
            _loc2_++;
         }
         this.authorList.dataProvider = _loc1_;
         this.authorList.rowHeight = 25;
         this.authorList.columns = ["name"];
         this.authorList.showHeaders = true;
         this.authorList.headerHeight = 0;
         this.authorList.resizableColumns = false;
         this.authorList.setStyle("cellRenderer",RoomListCellRenderer);
         this.authorList.setRendererStyle("textFormat",this._textFormat1);
      }
      
      private function drawTicks() : *
      {
         if(this._overwrite)
         {
            this.overwritetick.visible = true;
            this.saveAsNewTick.visible = false;
         }
         else
         {
            this.overwritetick.visible = false;
            this.saveAsNewTick.visible = true;
         }
         if(this.isPublic)
         {
            this.publicTick.visible = true;
         }
         else
         {
            this.publicTick.visible = false;
         }
      }
      
      private function onOverwriteToggleClicked(param1:MouseEvent) : *
      {
         if(param1.target.name == "overwritebutton")
         {
            this._overwrite = true;
         }
         else
         {
            this._overwrite = false;
         }
         this.drawTicks();
      }
      
      private function onOpenSourceClicked(param1:MouseEvent) : *
      {
         this.isOpenSource = !this.isOpenSource;
         if(this.isOpenSource)
         {
         }
      }
      
      private function onBackClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("backClicked"));
      }
      
      private function onSaveClicked(param1:MouseEvent) : *
      {
         this.saveLevelToServer();
      }
      
      private function saveLevelToServer() : *
      {
         var thumbData:String;
         var testBA:ByteArray;
         var db:String;
         var k:*;
         var loader:URLLoader;
         var urlreq:URLRequest;
         var urlvars:URLVariables;
         var i:int = 0;
         var s:String = null;
         var handleIOError:Function = null;
         var completed:Function = null;
         handleIOError = function(param1:Error):*
         {
         };
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
            if(_loc2_.data.code == "newmap_success" || _loc2_.data.code == "updatemap_success")
            {
               _levelDataRaw.name = mapname.text;
               _levelDataRaw.description = mapdescription.text;
               if(_loc2_.data.code == "newmap_success")
               {
                  _levelDataRaw.id = Number(_loc2_.data.mapid);
               }
               GameSession.networkEngine.sendStream.send("recvLevelSaved",_levelDataRaw.name,_levelDataRaw.description,_levelDataRaw.id);
            }
            dispatchEvent(new Event("backClicked"));
         };
         var tempArray:Array = new Array();
         i = 0;
         while(i < this._levelDataRaw.minimalBrickList.length)
         {
            if(this._levelDataRaw.minimalBrickList[i].health < 100)
            {
               tempArray.push({
                  "index":i,
                  "health":this._levelDataRaw.minimalBrickList[i].health
               });
               this._levelDataRaw.minimalBrickList[i].health = 100;
            }
            i++;
         }
         this._levelDataRaw.pvp = this.pvpCheckbox.on;
         this._levelDataRaw.edit = this.editCheckbox.on;
         this._levelDataRaw.teams = this.teamsCheckbox.on;
         this._levelDataRaw.terrainDamage = this.terrainDamageCheckbox.on;
         if(this.youtubeIDText.text.substr(0,10) != "YouTube ID")
         {
            this._levelDataRaw.youtubeThemeID = BottomBar.extractYouTubeID(this.youtubeIDText.text);
         }
         thumbData = GunGameMain.thumbnailRenderer.createThumbnailHex(this._levelDataRaw);
         testBA = new ByteArray();
         testBA.writeObject(this._levelDataRaw);
         testBA.compress();
         db = "";
         testBA.position = 0;
         i = 0;
         while(i < testBA.length)
         {
            s = testBA.readUnsignedByte().toString(16);
            s = s.length < 2 ? "0" + s : s;
            db += s;
            i++;
         }
         k = 0;
         while(k < tempArray.length)
         {
            this._levelDataRaw.minimalBrickList[k].health = tempArray[k].health;
            k++;
         }
         loader = new URLLoader();
         urlreq = new URLRequest("http://www.multiplayer.gg/gungame/scripts/maps3.php");
         urlvars = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.POST;
         urlvars.task = 1;
         urlvars.anticache = String(Math.random() * 100000);
         urlvars.authoridlist = this._levelDataRaw.authorIDArray.join("%");
         urlvars.mapname = escape(this.mapname.text);
         urlvars.opensource = 0;
         urlvars.mapdata = db;
         urlvars.thumbdata = thumbData;
         urlvars.description = escape(this.mapdescription.text);
         urlvars.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         if(this._overwrite && this._levelDataRaw.id != 0)
         {
            urlvars.mapid = this._levelDataRaw.id;
         }
         urlvars.password = GunGameMain.localPlayerAccount.password;
         urlvars.publicmap = String(Number(this.isPublic));
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleIOError);
         loader.load(urlreq);
      }
      
      public function destroy() : *
      {
         this._levelDataRaw = null;
      }
   }
}

