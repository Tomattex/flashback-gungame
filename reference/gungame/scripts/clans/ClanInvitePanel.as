// Readable reference copy - original obfuscated name: §_-7V§.§_-Jw§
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2040")]
   public class ClanInvitePanel extends MovieClip
   {
      
      public var invitebutton:MenuButton;
      
      public var label:TextField;
      
      public var inviteusername:TextField;
      
      public function ClanInvitePanel()
      {
         super();
         this.invitebutton.addEventListener(MouseEvent.CLICK,this.onSendInviteClicked);
      }
      
      private function onSendInviteClicked(param1:MouseEvent) : *
      {
         if(this.inviteusername.text != "")
         {
            this.sendServerRequest(this.inviteusername.text);
         }
      }
      
      private function sendServerRequest(param1:String) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var inviteName:String = param1;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            if(param1.target.data["code"] == "user_not_found")
            {
               label.text = "No player found under that name!";
            }
            else if(param1.target.data["code"] == "success")
            {
               inviteusername.text = "";
               label.text = inviteName + " has been sent an invite to join!";
            }
            else if(param1.target.data["code"] == "already_in_that_clan")
            {
               inviteusername.text = "";
               label.text = inviteName + " is already a member of this clan!";
            }
            else if(param1.target.data["code"] == "insufficient_privileges")
            {
               inviteusername.text = "";
               label.text = "You don\'t have the power to send invites!";
            }
         };
         this.label.text = "Sending invite...";
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 3;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.invitename = inviteName;
         variables.clanid = ClanScreen.myClanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

