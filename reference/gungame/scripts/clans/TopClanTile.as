// Readable reference copy - original obfuscated name: §_-7V§.§_-T7§
package clans
{
   import emblems.EmblemData;
   import emblems.EmblemView;
   import flash.display.MovieClip;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2110")]
   public class TopClanTile extends MovieClip
   {
      
      public var clanlevel:TextField;
      
      public var clantag:TextField;
      
      public var button:MenuButton;
      
      public var clanname:TextField;
      
      private var _id:Number;
      
      private var _emblem:EmblemView;
      
      public function TopClanTile(param1:Number, param2:String, param3:String, param4:EmblemData, param5:Number)
      {
         super();
         this._id = param1;
         this.clanname.text = param2;
         this.clantag.text = param3;
         this._emblem = new EmblemView(param4);
         var _temp_1:* = this._emblem;
         this._emblem.scaleY = 0.33;
         _temp_1.scaleX = 0.33;
         addChild(this._emblem);
         this._emblem.x = -50;
         this._emblem.y = -60;
         setChildIndex(this.clanlevel,this.numChildren - 1);
         setChildIndex(this.button,this.numChildren - 1);
         this.clanlevel.text = "Lv" + String(param5);
         tabChildren = false;
         tabEnabled = false;
      }
      
      public function get id() : Number
      {
         return this._id;
      }
   }
}

