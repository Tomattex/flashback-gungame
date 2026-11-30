// Readable reference copy - original obfuscated name: §_-7V§.§_-Ic§
package clans
{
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1984")]
   public class ClanMemberRow extends MovieClip
   {
      
      public var usernametext:TextField;
      
      public var demoteOrKickButton:MenuButton;
      
      public var demoteOrKickLabel:TextField;
      
      public var promoteButton:MenuButton;
      
      public var promoteLabel:TextField;
      
      public var contributedXPText:TextField;
      
      public var xpShareRatioText:TextField;
      
      private var memberUserID:Number;
      
      private var memberRank:Number;
      
      public function ClanMemberRow(param1:Number, param2:Number, param3:String, param4:String)
      {
         super();
         this.memberUserID = param1;
         this.memberRank = param2;
         this.demoteOrKickButton.addEventListener(MouseEvent.CLICK,this.onDemoteOrKickClicked);
         this.promoteButton.addEventListener(MouseEvent.CLICK,this.onPromoteClicked);
         if(this.memberRank == 0)
         {
            this.demoteOrKickLabel.text = "Kick";
         }
         else if(this.memberRank == 1)
         {
            this.promoteLabel.visible = false;
            this.promoteButton.visible = false;
         }
         else if(this.memberRank == 2)
         {
            this.promoteLabel.visible = false;
            this.promoteButton.visible = false;
            this.demoteOrKickLabel.visible = false;
            this.demoteOrKickButton.visible = false;
         }
         if(ClanScreen.myClanRank == 0)
         {
            this.promoteLabel.visible = false;
            this.promoteButton.visible = false;
            this.demoteOrKickLabel.visible = false;
            this.demoteOrKickButton.visible = false;
         }
         if(ClanScreen.myClanRank == 1)
         {
            this.promoteLabel.visible = false;
            this.promoteButton.visible = false;
            if(this.memberRank != 0)
            {
               this.demoteOrKickLabel.visible = false;
               this.demoteOrKickButton.visible = false;
            }
         }
         this.xpShareRatioText.text = param3;
         this.contributedXPText.text = param4;
         tabChildren = false;
         tabEnabled = false;
      }
      
      private function onDemoteOrKickClicked(param1:MouseEvent) : *
      {
         if(this.memberRank == 1)
         {
            this.changeMemberRank(false,false);
         }
         else if(this.memberRank == 0)
         {
            this.changeMemberRank(false,true);
         }
      }
      
      private function onPromoteClicked(param1:MouseEvent) : *
      {
         this.changeMemberRank(true,false);
      }
      
      private function changeMemberRank(param1:Boolean, param2:Boolean) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var promotion:Boolean = param1;
         var kick:Boolean = param2;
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
            dispatchEvent(new Event("rankChanged"));
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         if(kick)
         {
            variables.task = 5;
            variables.userleavingclanid = this.memberUserID;
         }
         else
         {
            variables.task = 12;
            variables.useridbeingmodified = this.memberUserID;
         }
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         if(promotion)
         {
            variables.newrank = 1;
         }
         else
         {
            variables.newrank = 0;
         }
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function destroy() : *
      {
         this.demoteOrKickButton.removeEventListener(MouseEvent.CLICK,this.onDemoteOrKickClicked);
         this.promoteButton.removeEventListener(MouseEvent.CLICK,this.onPromoteClicked);
      }
   }
}

