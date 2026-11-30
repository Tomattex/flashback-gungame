// Readable reference copy - original obfuscated name: §_-bS§.§_-fg§
package mainmenu
{
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1350")]
   public class PlayerInfoCard extends MovieClip
   {
      
      public var leveltext:TextField;
      
      public var goldIcon:MovieClip;
      
      public var secondaryCurrencyText:TextField;
      
      public var avatarMask:MovieClip;
      
      public var clanInfoText:TextField;
      
      public var nametext:TextField;
      
      private var levelIconBitmap:Bitmap;
      
      private var avatarGraphic:ChampionGraphic;
      
      public function PlayerInfoCard()
      {
         super();
      }
      
      public function updatePlayerInfo(param1:String, param2:Number, param3:String, param4:ChampionGraphicData, param5:Number) : *
      {
         if(this.levelIconBitmap)
         {
            removeChild(this.levelIconBitmap);
            this.levelIconBitmap = null;
         }
         this.nametext.text = param1;
         this.leveltext.text = "Level " + String(param2);
         if(param3 == "")
         {
            this.clanInfoText.text = "No clan";
         }
         else
         {
            this.clanInfoText.text = param3;
         }
         this.secondaryCurrencyText.text = String(param5);
         var _loc6_:Number = this.goldIcon.width + this.secondaryCurrencyText.textWidth;
         this.goldIcon.x = 133.5 + (115 - _loc6_) / 2;
         this.secondaryCurrencyText.x = this.goldIcon.x + this.goldIcon.width;
         var _loc7_:Class = getDefinitionByName("li" + String(param2)) as Class;
         this.levelIconBitmap = new Bitmap(new _loc7_());
         addChild(this.levelIconBitmap);
         this.levelIconBitmap.x = 238;
         this.levelIconBitmap.y = 13;
         this.levelIconBitmap.width = 52;
         this.levelIconBitmap.height = 69.3;
         this.levelIconBitmap.smoothing = true;
         if(this.avatarGraphic)
         {
            this.removeChampion();
         }
         this.createChampionPreview(param4);
      }
      
      private function createChampionPreview(param1:ChampionGraphicData) : *
      {
         this.avatarGraphic = new ChampionGraphic(param1);
         var _temp_1:* = this.avatarGraphic;
         this.avatarGraphic.scaleY = 2;
         _temp_1.scaleX = 2;
         this.avatarGraphic.x = 22;
         this.avatarGraphic.y = 24;
         addChild(this.avatarGraphic);
         this.avatarGraphic.mask = this.avatarMask;
      }
      
      private function removeChampion() : *
      {
         removeChild(this.avatarGraphic);
         this.avatarGraphic.destroy();
         this.avatarGraphic = null;
      }
   }
}

