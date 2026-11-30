// Readable reference copy - original obfuscated name: §_-7V§.§_-2I§
package clans
{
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2034")]
   public class ClanManageMembersPanel extends MovieClip
   {
      
      public var scrollbar:SimpleButton;
      
      public var membersListMask:MovieClip;
      
      public var scrollbartrack:MovieClip;
      
      public var managecontainer:MovieClip;
      
      private var _rowArray:Array;
      
      private var scrollDragOffsetY:Number;
      
      public function ClanManageMembersPanel()
      {
         super();
         this.managecontainer.mask = this.membersListMask;
         this.scrollbar.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollbarMouseDown);
      }
      
      public function reloadData() : *
      {
         this.clearMemberRows();
         this.loadClanMembers();
      }
      
      private function clearMemberRows() : *
      {
         var _loc1_:* = undefined;
         this.managecontainer.highcommandlabel.visible = false;
         this.managecontainer.memberslabel.visible = false;
         if(this._rowArray)
         {
            _loc1_ = 0;
            while(_loc1_ < this._rowArray.length)
            {
               this.managecontainer.removeChild(this._rowArray[_loc1_]);
               this._rowArray[_loc1_].destroy();
               this._rowArray[_loc1_].removeEventListener("rankChanged",this.handleRankChanged);
               this._rowArray[_loc1_] = null;
               _loc1_++;
            }
         }
      }
      
      private function handleRankChanged(param1:Event) : *
      {
         this.reloadData();
      }
      
      private function loadClanMembers() : *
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
            var addRow:Function;
            var yPos:Number = NaN;
            var rank1Count:Number = NaN;
            var rank0Count:Number = NaN;
            var rank2Count:Number = NaN;
            var i:* = undefined;
            var evt:Event = param1;
            if(evt.target.data["code"] != "success")
            {
               throw new Error("ERROR! PHP Didn\'t return success, instead returned: " + evt.target.data["code"]);
            }
            addRow = function(param1:Number, param2:Number, param3:String, param4:Number, param5:String):*
            {
               var _loc6_:String = String(param4 * 100) + "%";
               var _loc7_:ClanMemberRow = new ClanMemberRow(param1,param2,_loc6_,String(param5 + "xp"));
               _loc7_.usernametext.text = param3;
               _loc7_.x = 5;
               _loc7_.y = yPos;
               yPos += 30;
               managecontainer.addChild(_loc7_);
               _rowArray.push(_loc7_);
               _loc7_.addEventListener("rankChanged",handleRankChanged);
            };
            managecontainer.highcommandlabel.visible = false;
            managecontainer.memberslabel.visible = false;
            managecontainer.founderlabel.visible = false;
            yPos = -40;
            _rowArray = new Array();
            rank1Count = 0;
            rank0Count = 0;
            rank2Count = 0;
            i = 0;
            while(i < Number(evt.target.data["membercount"]))
            {
               if(Number(evt.target.data["memberrank" + i] == 1))
               {
                  rank1Count++;
               }
               else if(Number(evt.target.data["memberrank" + i] == 0))
               {
                  rank0Count++;
               }
               else if(Number(evt.target.data["memberrank" + i] == 2))
               {
                  rank2Count++;
               }
               i++;
            }
            if(rank2Count > 0)
            {
               managecontainer.founderlabel.visible = true;
               yPos += 40;
            }
            i = 0;
            while(i < Number(evt.target.data["membercount"]))
            {
               if(Number(evt.target.data["memberrank" + i] == 2))
               {
                  addRow(Number(evt.target.data["memberid" + i]),Number(evt.target.data["memberrank" + i]),evt.target.data["membername" + i],evt.target.data["memberratio" + i],evt.target.data["membercontributed" + i]);
               }
               i++;
            }
            if(rank1Count > 0)
            {
               managecontainer.highcommandlabel.visible = true;
               managecontainer.highcommandlabel.y = yPos;
               yPos += 40;
            }
            i = 0;
            while(i < Number(evt.target.data["membercount"]))
            {
               if(Number(evt.target.data["memberrank" + i] == 1))
               {
                  addRow(Number(evt.target.data["memberid" + i]),Number(evt.target.data["memberrank" + i]),evt.target.data["membername" + i],evt.target.data["memberratio" + i],evt.target.data["membercontributed" + i]);
               }
               i++;
            }
            if(rank0Count > 0)
            {
               managecontainer.memberslabel.y = yPos;
               yPos += 40;
               managecontainer.memberslabel.visible = true;
            }
            i = 0;
            while(i < Number(evt.target.data["membercount"]))
            {
               if(Number(evt.target.data["memberrank" + i] == 0))
               {
                  addRow(Number(evt.target.data["memberid" + i]),Number(evt.target.data["memberrank" + i]),evt.target.data["membername" + i],evt.target.data["memberratio" + i],evt.target.data["membercontributed" + i]);
               }
               i++;
            }
            if(managecontainer.height > membersListMask.height)
            {
               scrollbartrack.visible = true;
               scrollbar.visible = true;
            }
            else
            {
               scrollbartrack.visible = false;
               scrollbar.visible = false;
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 17;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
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
         var _loc3_:* = 235 - this.scrollbar.height;
         this.scrollbar.y = Math.max(this.scrollbar.y,-50);
         this.scrollbar.y = Math.min(this.scrollbar.y,_loc3_);
         var _loc4_:* = (this.scrollbar.y - -50) / (_loc3_ - -50);
         this.managecontainer.y = -Math.max(this.managecontainer.height + 5 - this.membersListMask.height,0) * _loc4_;
      }
      
      private function updateScrollContentPosition() : *
      {
         var _loc2_:* = 235 - this.scrollbar.height;
         var _loc3_:* = (this.scrollbar.y - -50) / (_loc2_ - -50);
         this.managecontainer.y = -Math.max(this.managecontainer.height + 5 - this.membersListMask.height,0) * _loc3_;
      }
      
      private function onScrollbarMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
      }
   }
}

