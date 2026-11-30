// Readable reference copy - original obfuscated name: §_-1g§.§_-IW§
package scoreboardui
{
   import mainmenu.CloseButton;
   import events.KickButtonEvent;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.DropShadowFilter;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol841")]
   public class ScoreboardRow extends MovieClip
   {
      
      public var leveltext:TextField;
      
      public var pingText:TextField;
      
      public var localPlayerHighlight:MovieClip;
      
      public var nametext:TextField;
      
      public var deathsText:TextField;
      
      public var killsText:TextField;
      
      private var avatarGraphic:ChampionGraphic;
      
      public var score:Number;
      
      private var kickButton:CloseButton;
      
      public var id:Number;
      
      public function ScoreboardRow(param1:String, param2:String, param3:Number, param4:Number, param5:Number, param6:Number, param7:ChampionGraphicData, param8:Number, param9:Number, param10:String)
      {
         var dropShadow:DropShadowFilter;
         var _flagBitmap:Bitmap = null;
         var bmdClassString:String = null;
         var bmdClass:Class = null;
         var name:String = param1;
         var clantag:String = param2;
         var kills:Number = param3;
         var deaths:Number = param4;
         var ping:Number = param5;
         var team:Number = param6;
         var championGraphicData:ChampionGraphicData = param7;
         var level:Number = param8;
         var id:Number = param9;
         var countryCode:String = param10;
         super();
         this.score = kills;
         this.id = id;
         dropShadow = new DropShadowFilter();
         dropShadow.distance = 0;
         dropShadow.angle = 45;
         dropShadow.alpha = 1;
         dropShadow.blurX = 4;
         dropShadow.blurY = 4;
         dropShadow.strength = 0.7;
         dropShadow.quality = 1;
         dropShadow.inner = false;
         dropShadow.knockout = false;
         dropShadow.hideObject = false;
         if(team == 0)
         {
            dropShadow.color = ScoreboardPanel.freeForAllColor;
         }
         else if(team == 1)
         {
            dropShadow.color = ScoreboardPanel.blueTeamColor;
         }
         else if(team == 2)
         {
            dropShadow.color = ScoreboardPanel.redTeamColor;
         }
         this.nametext.filters = this.killsText.filters = this.deathsText.filters = [dropShadow];
         if(clantag == "")
         {
            this.nametext.text = name;
         }
         else
         {
            this.nametext.htmlText = "<font color=\'#AFBBC5\'>" + clantag + "</font><font color=\'#E7EDF3\'> " + name + "</font>";
         }
         this.leveltext.text = String(level);
         this.killsText.text = String(kills);
         this.deathsText.text = String(deaths);
         this.pingText.text = String(ping) + "ms";
         this.avatarGraphic = new ChampionGraphic(championGraphicData);
         addChild(this.avatarGraphic);
         this.avatarGraphic.y = -2;
         this.avatarGraphic.x = -8;
         this.kickButton = new CloseButton();
         this.kickButton.x = 528;
         this.kickButton.y = 1;
         this.kickButton.width = this.kickButton.height = 24;
         addChild(this.kickButton);
         this.kickButton.name = "kickbutton";
         if(GameSession.localPlayerIndex != 0 || id == 0 || GameSession.players[id].peerID == "abcdefg")
         {
            this.kickButton.grey();
         }
         else
         {
            this.kickButton.addEventListener(MouseEvent.MOUSE_DOWN,this.onKickButtonClicked);
         }
         this.nametext.mouseEnabled = false;
         this.leveltext.mouseEnabled = false;
         this.killsText.mouseEnabled = false;
         this.deathsText.mouseEnabled = false;
         this.pingText.mouseEnabled = false;
         if(id != GameSession.localPlayerIndex)
         {
            this.localPlayerHighlight.visible = false;
         }
         try
         {
            bmdClassString = countryCode.toLowerCase() + "_gif";
            bmdClass = getDefinitionByName(bmdClassString) as Class;
            _flagBitmap = new Bitmap(new bmdClass());
            addChild(_flagBitmap);
            _flagBitmap.x = 20;
            _flagBitmap.y = 7;
         }
         catch(e:Error)
         {
         }
      }
      
      private function onKickButtonClicked(param1:Event) : *
      {
         dispatchEvent(new KickButtonEvent(KickButtonEvent.KICK_CLICKED,this.id));
      }
      
      public function destroy() : *
      {
         this.avatarGraphic.destroy();
         this.avatarGraphic = null;
      }
   }
}

