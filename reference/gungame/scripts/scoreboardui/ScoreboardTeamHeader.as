// Readable reference copy - original obfuscated name: §_-1g§.§_-Lx§
package scoreboardui
{
   import flash.display.MovieClip;
   import flash.filters.DropShadowFilter;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol832")]
   public class ScoreboardTeamHeader extends MovieClip
   {
      
      public var limitValueText:TextField;
      
      public var nametext:TextField;
      
      public var blue:MovieClip;
      
      public var red:MovieClip;
      
      public function ScoreboardTeamHeader(param1:Number, param2:Number)
      {
         super();
         var _loc3_:DropShadowFilter = new DropShadowFilter();
         _loc3_.distance = 0;
         _loc3_.angle = 45;
         _loc3_.alpha = 1;
         _loc3_.blurX = 4;
         _loc3_.blurY = 4;
         _loc3_.strength = 0.7;
         _loc3_.quality = 1;
         _loc3_.inner = false;
         _loc3_.knockout = false;
         _loc3_.hideObject = false;
         if(param1 == 0)
         {
            _loc3_.color = ScoreboardPanel.freeForAllColor;
            this.nametext.text = "Free For All";
            this.limitValueText.visible = false;
            this.blue.visible = this.red.visible = false;
         }
         else if(param1 == 1)
         {
            _loc3_.color = ScoreboardPanel.blueTeamColor;
            this.nametext.text = "Blue Team";
            this.red.visible = false;
         }
         else if(param1 == 2)
         {
            _loc3_.color = ScoreboardPanel.redTeamColor;
            this.nametext.text = "Red Team";
            this.blue.visible = false;
         }
         this.nametext.filters = this.limitValueText.filters = [_loc3_];
         this.limitValueText.text = String(param2);
      }
   }
}

