// Readable reference copy - original obfuscated name: ui.§_-bK§
package ui
{
   import caurina_transitions.Tweener;
   import flash.display.MovieClip;
   import flash.filters.GlowFilter;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1238")]
   public class TeamScoreText extends MovieClip
   {
      
      public var scoreTextClip:MovieClip;
      
      public function TeamScoreText()
      {
         super();
      }
      
      public function setTeamColor(param1:String) : *
      {
         var _loc2_:GlowFilter = new GlowFilter();
         _loc2_.inner = false;
         _loc2_.blurX = 3;
         _loc2_.blurY = 3;
         _loc2_.strength = 7;
         if(param1 == "blue")
         {
            _loc2_.color = 3311565;
         }
         else
         {
            _loc2_.color = 12011592;
         }
         this.scoreTextClip.textfield.filters = [_loc2_];
      }
      
      public function updateText(param1:String) : *
      {
         var _loc2_:String = this.scoreTextClip.textfield.text;
         this.scoreTextClip.textfield.text = param1;
         if(_loc2_ != param1)
         {
            var _temp_1:* = this.scoreTextClip;
            this.scoreTextClip.scaleY = 1.4;
            _temp_1.scaleX = 1.4;
            Tweener.addTween(this.scoreTextClip,{
               "scaleX":1,
               "scaleY":1,
               "time":0.2,
               "transition":"linear"
            });
         }
      }
   }
}

