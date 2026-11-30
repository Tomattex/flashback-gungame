// Readable reference copy - original obfuscated name: §_-Hf§
package
{
   import levels.LevelDataRaw;
   import network.RoomListCellRenderer;
   import events.LevelLoadedEvent;
   import fl.controls.DataGrid;
   import fl.data.DataProvider;
   import fl.events.ListEvent;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.ByteArray;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1472")]
   public class LevelVault extends MovieClip
   {
      
      public var authorstick:MovieClip;
      
      public var topMonthTick:MovieClip;
      
      public var authorsbutton:MenuButton;
      
      public var backbutton:MenuButton;
      
      public var topweekbutton:MenuButton;
      
      public var topWeekTick:MovieClip;
      
      public var topAllTick:MovieClip;
      
      public var clearSearchButton:MenuButton;
      
      public var spinner:MovieClip;
      
      public var namesTick:MovieClip;
      
      public var allbutton:MenuButton;
      
      public var favouritesbutton:MenuButton;
      
      public var namesbutton:MenuButton;
      
      public var searchText:TextField;
      
      public var featuredbutton:MenuButton;
      
      public var topmonthbutton:MenuButton;
      
      public var newesttick:MovieClip;
      
      public var levelList:DataGrid;
      
      public var loadLevelButton:MenuButton;
      
      public var newestbutton:MenuButton;
      
      public var topallbutton:MenuButton;
      
      public var sortOptionsCover:MovieClip;
      
      public var mylevelsbutton:MenuButton;
      
      public var vaultTitleText:TextField;
      
      public var searchButton:MenuButton;
      
      private var searchType:String = "featured";
      
      private var sortOn:Number = 0;
      
      private var searchField:String = "name";
      
      private var searchString:String = "";
      
      private var startingFrom:Number = 0;
      
      private var resultsPerPage:Number = 20;
      
      private var selectedLevelID:Number = NaN;
      
      private var levelListItems:Array;
      
      private var _textFormat1:TextFormat = new TextFormat();
      
      private var descriptionTooltip:LevelDescriptionTooltip;
      
      private var tooltipThumbnail:LevelThumbnail;
      
      public function LevelVault()
      {
         super();
         this._textFormat1.size = 13;
         this._textFormat1.color = 16777215;
         this._textFormat1.bold = true;
         this._textFormat1.font = "Arial";
         this.tabChildren = false;
         this.mylevelsbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.favouritesbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.allbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.featuredbutton.addEventListener(MouseEvent.CLICK,this.onTabButtonClicked);
         this.newestbutton.addEventListener(MouseEvent.CLICK,this.onSortButtonClicked);
         this.topweekbutton.addEventListener(MouseEvent.CLICK,this.onSortButtonClicked);
         this.topmonthbutton.addEventListener(MouseEvent.CLICK,this.onSortButtonClicked);
         this.topallbutton.addEventListener(MouseEvent.CLICK,this.onSortButtonClicked);
         this.namesbutton.addEventListener(MouseEvent.CLICK,this.onSearchFieldClicked);
         this.authorsbutton.addEventListener(MouseEvent.CLICK,this.onSearchFieldClicked);
         this.searchButton.addEventListener(MouseEvent.CLICK,this.onSearchClicked);
         this.clearSearchButton.addEventListener(MouseEvent.CLICK,this.onClearSearchClicked);
         this.backbutton.addEventListener(MouseEvent.CLICK,this.onBackClicked);
         this.loadLevelButton.addEventListener(MouseEvent.CLICK,this.onLoadLevelClicked);
         this.levelList.addEventListener(Event.CHANGE,this.listRowClicked);
         this.levelList.addEventListener(ListEvent.ITEM_ROLL_OVER,this.listRowRolledOver);
         this.levelList.addEventListener(ListEvent.ITEM_ROLL_OUT,this.listRowRolledOut);
         this.sortOptionsCover.visible = true;
         this.drawTicks();
         this.sendServerRequest();
         this.displayLoading();
         this.updateVaultTitle();
      }
      
      private function updateVaultTitle() : *
      {
         var _loc1_:String = null;
         switch(this.searchType)
         {
            case "featured":
               _loc1_ = "Featured";
               break;
            case "author":
               _loc1_ = "My Levels";
               break;
            case "all":
               _loc1_ = "All Levels";
               break;
            case "favourites":
               _loc1_ = "My Favourites";
         }
         this.vaultTitleText.text = "Load Level - " + _loc1_;
      }
      
      private function drawTicks() : *
      {
         this.newesttick.visible = this.topWeekTick.visible = this.topMonthTick.visible = this.topAllTick.visible = false;
         switch(this.sortOn)
         {
            case 0:
               this.newesttick.visible = true;
               break;
            case 1:
               this.topWeekTick.visible = true;
               break;
            case 2:
               this.topMonthTick.visible = true;
               break;
            case 3:
               this.topAllTick.visible = true;
         }
         this.namesTick.visible = this.authorstick.visible = false;
         switch(this.searchField)
         {
            case "name":
               this.namesTick.visible = true;
               break;
            case "author":
               this.authorstick.visible = true;
         }
      }
      
      private function onTabButtonClicked(param1:MouseEvent) : *
      {
         switch(param1.target.name)
         {
            case "mylevelsbutton":
               this.searchType = "author";
               break;
            case "favouritesbutton":
               this.searchType = "favourites";
               break;
            case "allbutton":
               this.searchType = "all";
               break;
            case "featuredbutton":
               this.searchType = "featured";
         }
         if(this.searchType == "author" || this.searchType == "favourites" || this.searchType == "featured")
         {
            this.sortOptionsCover.visible = true;
         }
         else
         {
            this.sortOptionsCover.visible = false;
         }
         this.startingFrom = 0;
         this.searchString = this.searchText.text = "";
         this.sendServerRequest();
         this.displayLoading();
         this.updateVaultTitle();
      }
      
      private function onSearchFieldClicked(param1:MouseEvent) : *
      {
         switch(param1.target.name)
         {
            case "namesbutton":
               this.searchField = "name";
               break;
            case "authorsbutton":
               this.searchField = "author";
         }
         this.drawTicks();
      }
      
      private function onSortButtonClicked(param1:MouseEvent) : *
      {
         switch(param1.target.name)
         {
            case "newestbutton":
               this.sortOn = 0;
               break;
            case "topweekbutton":
               this.sortOn = 1;
               break;
            case "topmonthbutton":
               this.sortOn = 2;
               break;
            case "topallbutton":
               this.sortOn = 3;
         }
         this.startingFrom = 0;
         this.drawTicks();
         this.sendServerRequest();
         this.displayLoading();
      }
      
      private function onSearchClicked(param1:MouseEvent) : *
      {
         this.searchString = this.searchText.text;
         this.sendServerRequest();
         this.displayLoading();
      }
      
      private function onClearSearchClicked(param1:MouseEvent) : *
      {
         var _temp_1:* = this;
         this.searchText.text = "";
         _temp_1.searchString = "";
         this.sendServerRequest();
         this.displayLoading();
      }
      
      private function onBackClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("backClicked"));
      }
      
      private function onLoadLevelClicked(param1:MouseEvent) : *
      {
         if(!isNaN(this.selectedLevelID))
         {
            this.requestLevel(this.selectedLevelID);
         }
      }
      
      private function listRowClicked(param1:Event) : *
      {
         this.selectedLevelID = param1.target.selectedItem.id;
      }
      
      private function listRowRolledOver(param1:ListEvent) : *
      {
         var _loc2_:Number = NaN;
         if(!this.descriptionTooltip)
         {
            this.descriptionTooltip = new LevelDescriptionTooltip();
            addChild(this.descriptionTooltip);
            this.descriptionTooltip.x = stage.mouseX - this.x + 10;
            this.descriptionTooltip.y = stage.mouseY - this.y + 10;
            this.descriptionTooltip.text.text = "Description:\n" + param1.item.description;
            this.descriptionTooltip.tooltipBackground.height = this.descriptionTooltip.text.textHeight + 10;
            _loc2_ = 0;
            if(param1.item.thumbdata != "")
            {
               this.tooltipThumbnail = new LevelThumbnail();
               this.tooltipThumbnail.showThumbnailFromHex(param1.item.thumbdata);
               this.tooltipThumbnail.addEventListener("thumbDrawn",this.onThumbnailDrawn,false,0,true);
               this.descriptionTooltip.addChild(this.tooltipThumbnail);
               this.descriptionTooltip.tooltipBackground.height = this.descriptionTooltip.text.textHeight + 10;
            }
         }
      }
      
      private function onThumbnailDrawn(param1:Event) : *
      {
         param1.target.y = this.descriptionTooltip.text.textHeight + 10;
         param1.target.x = 7;
         this.descriptionTooltip.tooltipBackground.height = this.descriptionTooltip.text.textHeight + 10 + param1.target.height + 10;
      }
      
      private function listRowRolledOut(param1:ListEvent) : *
      {
         removeChild(this.descriptionTooltip);
         this.descriptionTooltip = null;
         if(this.tooltipThumbnail)
         {
            this.tooltipThumbnail.removeEventListener("thumbDrawn",this.onThumbnailDrawn);
            this.tooltipThumbnail = null;
         }
      }
      
      private function sendServerRequest() : *
      {
         var completed:Function = null;
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
            displayLoadingComplete();
            gotList(_loc2_.data);
         };
         var loader:URLLoader = new URLLoader();
         var urlreq:URLRequest = new URLRequest("http://www.multiplayer.gg/gungame/scripts/maps3.php");
         var urlvars:URLVariables = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.POST;
         urlvars.anticache = String(Math.random() * 100000);
         urlvars.task = 2;
         urlvars.sorton = this.sortOn;
         urlvars.startingfrom = this.startingFrom;
         urlvars.noresults = this.resultsPerPage;
         urlvars.searchstring = this.searchString;
         if(this.searchString != "")
         {
            urlvars.searchfield = this.searchField;
         }
         else
         {
            urlvars.searchfield = "";
         }
         urlvars.searchtype = this.searchType;
         urlvars.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
      }
      
      private function gotList(param1:Object) : *
      {
         var _loc2_:* = 0;
         while(_loc2_ < param1.cant)
         {
            this.levelListItems.push({
               "id":param1["mapid" + _loc2_],
               "name":unescape(param1["mapname" + _loc2_]),
               "opensource":param1["opensource" + _loc2_],
               "created":param1["created" + _loc2_],
               "modified":param1["modified" + _loc2_],
               "description":unescape(param1["description" + _loc2_]),
               "favourites":param1["faves" + _loc2_],
               "authors":param1["authors" + _loc2_],
               "thumbdata":param1["thumbdata" + _loc2_]
            });
            _loc2_++;
         }
         var _loc3_:DataProvider = new DataProvider();
         var _loc4_:* = 0;
         while(_loc4_ < this.levelListItems.length)
         {
            _loc3_.addItem(this.levelListItems[_loc4_]);
            _loc4_++;
         }
         this.levelList.removeAll();
         this.levelList.dataProvider = _loc3_;
         this.levelList.rowHeight = 25;
         this.levelList.columns = ["name","authors","favourites"];
         this.levelList.columns[0].width = 220;
         this.levelList.columns[1].width = 220;
         this.levelList.showHeaders = true;
         this.levelList.headerHeight = 0;
         this.levelList.resizableColumns = false;
         this.levelList.setStyle("cellRenderer",RoomListCellRenderer);
         this.levelList.setRendererStyle("textFormat",this._textFormat1);
         if(this.levelListItems.length >= 1)
         {
         }
         this.levelList.verticalScrollBar.addEventListener(Event.SCROLL,this.onLevelListScroll);
      }
      
      private function requestLevel(param1:Number) : *
      {
         var completed:Function = null;
         var mapID:Number = param1;
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
            gotMap(_loc2_.data);
         };
         var loader:URLLoader = new URLLoader();
         var urlreq:URLRequest = new URLRequest("http://www.multiplayer.gg/gungame/scripts/maps3.php");
         var urlvars:URLVariables = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.POST;
         urlvars.anticache = String(Math.random() * 100000);
         urlvars.task = 3;
         urlvars.mapid = mapID;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
      }
      
      private function gotMap(param1:Object) : *
      {
         var _loc4_:int = 0;
         var _loc2_:Array = param1.data.split("");
         var _loc3_:ByteArray = new ByteArray();
         _loc4_ = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_[int(_loc4_ * 0.5)] = "0x" + _loc2_[_loc4_] + _loc2_[_loc4_ + 1];
            _loc4_ += 2;
         }
         _loc3_.position = 0;
         _loc3_.uncompress();
         var _loc5_:LevelDataRaw = _loc3_.readObject();
         _loc5_.id = Number(param1.mapid);
         _loc5_.name = unescape(param1.mapname);
         _loc5_.description = unescape(param1.description);
         _loc5_.authorNameArray = param1.authors.split("%");
         _loc5_.authorIDArray = param1.authorids.split("%");
         _loc5_.isPublicMap = Boolean(Number(param1.publicmap));
         _loc4_ = 0;
         while(_loc4_ < _loc5_.authorIDArray.length)
         {
            _loc5_.authorIDArray[_loc4_] = Number(_loc5_.authorIDArray[_loc4_]);
            _loc4_++;
         }
         dispatchEvent(new LevelLoadedEvent(LevelLoadedEvent.LEVEL_LOADED,_loc5_));
      }
      
      private function displayLoading() : *
      {
         this.levelListItems = [];
         this.levelList.removeAll();
         this.spinner.visible = true;
      }
      
      private function displayLoadingComplete() : *
      {
         this.spinner.visible = false;
      }
      
      private function onLevelListScroll(param1:Event) : *
      {
         if(this.levelList.verticalScrollPosition == this.levelList.verticalScrollBar.maxScrollPosition)
         {
            this.levelList.verticalScrollBar.removeEventListener(Event.SCROLL,this.onLevelListScroll);
            this.loadNextPage();
         }
      }
      
      private function loadNextPage() : *
      {
         this.startingFrom += this.resultsPerPage;
         this.sendServerRequest();
      }
   }
}

