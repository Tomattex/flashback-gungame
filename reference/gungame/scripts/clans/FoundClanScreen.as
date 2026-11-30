// Readable reference copy - original obfuscated name: §_-7V§.§_-Co§
package clans
{
   import emblems.EmblemData;
   import emblems.EmblemView;
   import emblems.EmblemEditorEvent;
   import emblems.EmblemEditor;
   import mainmenu.CloseButton;
   import dialogs.MessageBox;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2106")]
   public class FoundClanScreen extends MovieClip
   {
      
      public var clantag:TextField;
      
      public var emblembutton:MenuButton;
      
      public var createbutton:MenuButton;
      
      public var clanname:TextField;
      
      public var returnbutton:CloseButton;
      
      private var currentEmblemData:EmblemData;
      
      private var emblemEditor:EmblemEditor;
      
      private var _emblem:EmblemView;
      
      private var foundClanAlertBox:MessageBox;
      
      public function FoundClanScreen()
      {
         super();
         this.returnbutton.addEventListener(MouseEvent.CLICK,this.returnClicked);
         this.createbutton.addEventListener(MouseEvent.CLICK,this.onCreateClanClicked);
         this.emblembutton.addEventListener(MouseEvent.CLICK,this.onEmblemButtonClicked);
         this.currentEmblemData = new EmblemData();
         this._emblem = new EmblemView(this.currentEmblemData);
         this._emblem.x = -115;
         this._emblem.y = -168;
         addChild(this._emblem);
         this._emblem.width = 240;
         this._emblem.height = 200;
         setChildIndex(this.emblembutton,numChildren - 1);
         this.tabEnabled = false;
         this.tabChildren = false;
      }
      
      private function onEmblemButtonClicked(param1:MouseEvent) : *
      {
         this.emblemEditor = new EmblemEditor(this.currentEmblemData);
         addChild(this.emblemEditor);
         this.emblemEditor.x = -412;
         this.emblemEditor.y = -274;
         this.emblemEditor.addEventListener(EmblemEditorEvent.EMBLEM_DISCARD,this.handleEmblemDiscard);
         this.emblemEditor.addEventListener(EmblemEditorEvent.EMBLEM_SAVE,this.handleEmblemSave);
      }
      
      private function handleEmblemDiscard(param1:EmblemEditorEvent) : *
      {
         this.closeEmblemEditor();
      }
      
      private function handleEmblemSave(param1:EmblemEditorEvent) : *
      {
         this.currentEmblemData = param1.emblemData;
         this.closeEmblemEditor();
         this._emblem.updateEmblemData(this.currentEmblemData);
      }
      
      private function closeEmblemEditor() : *
      {
         removeChild(this.emblemEditor);
         this.emblemEditor.removeEventListener(EmblemEditorEvent.EMBLEM_DISCARD,this.handleEmblemDiscard);
         this.emblemEditor.removeEventListener(EmblemEditorEvent.EMBLEM_SAVE,this.handleEmblemSave);
         this.emblemEditor = null;
      }
      
      private function onCreateClanClicked(param1:MouseEvent) : *
      {
         if(this.clanname.text != "" && this.clantag.text != "")
         {
            this.createClan(this.clanname.text,this.clantag.text);
         }
      }
      
      private function returnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("returnClicked"));
      }
      
      private function createClan(param1:String, param2:String) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var clanName:String = param1;
         var clanTag:String = param2;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            var _loc2_:String = param1.target.data["code"];
            if(_loc2_ == "insufficient_funds")
            {
               showNotification("Failed","You don\'t have enough gold");
            }
            else if(_loc2_ == "already_in_a_clan")
            {
               showNotification("Failed","You must leave your current clan first");
            }
            else if(_loc2_ == "name_taken")
            {
               showNotification("Failed","That clan name has been taken, please choose another");
            }
            else if(_loc2_ == "tag_taken")
            {
               showNotification("Failed","That clan tag has been taken, please choose another");
            }
            else
            {
               if(param1.target.data["code"] != "success")
               {
                  throw new Error("ERROR! PHP Didn\'t return success, instead returned: " + param1.target.data["code"]);
               }
               GunGameMain.localPlayerAccount.playerStats.secondaryCurrency = Number(param1.target.data["newsecondarybalance"]);
               dispatchEvent(new Event("newClanCreated",true));
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 1;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanname = clanName;
         variables.clantag = clanTag;
         variables.clanemblemdata = ChazTools.anythingToDatabaseString(this.currentEmblemData);
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function showNotification(param1:String, param2:String) : *
      {
         if(this.foundClanAlertBox)
         {
            return;
         }
         this.foundClanAlertBox = new MessageBox(param1,param2,"Ok",false);
         addChild(this.foundClanAlertBox);
         this.foundClanAlertBox.x = -(this.foundClanAlertBox.width / 2);
         this.foundClanAlertBox.y = -(this.foundClanAlertBox.height / 2);
         this.foundClanAlertBox.addEventListener("buttonClicked",this.onAlertBoxClosed);
      }
      
      private function onAlertBoxClosed(param1:Event) : *
      {
         this.foundClanAlertBox.removeEventListener("buttonClicked",this.onAlertBoxClosed);
         removeChild(this.foundClanAlertBox);
         this.foundClanAlertBox = null;
      }
   }
}

