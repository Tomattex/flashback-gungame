// Readable reference copy - original obfuscated name: NotificationFlagObject
package
{
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1018")]
   public class NotificationFlagObject extends MovieClip
   {
      
      public static var notificationPadding:Number = 5;
      
      public static var notificationHeight:Number = 32;
      
      public var maintext:TextField;
      
      private var iconBitmap:Bitmap;
      
      public var expiryTime:Number;
      
      public function NotificationFlagObject(param1:String, param2:String, param3:Number, param4:Number)
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         super();
         this.expiryTime = param4;
         if(param1 == "capture")
         {
            this.maintext.text = param2 + " captured the ";
         }
         else if(param1 == "taken")
         {
            this.maintext.text = param2 + " has taken the ";
         }
         else if(param1 == "return")
         {
            this.maintext.text = param2 + " returned the ";
         }
         if(param3 == 1)
         {
            this.maintext.text += "Blue flag!";
            this.iconBitmap = new Bitmap(new gp1_f_1());
         }
         else
         {
            this.maintext.text += "Red flag!";
            this.iconBitmap = new Bitmap(new gp1_f_2());
         }
         addChild(this.iconBitmap);
         this.iconBitmap.x = 0;
         this.iconBitmap.y = (notificationHeight - this.iconBitmap.height) / 2;
         this.maintext.x = notificationPadding + this.iconBitmap.width;
         this.maintext.y = (notificationHeight - this.maintext.height) / 2;
         _loc5_ = 0;
         _loc6_ = 1909027;
         _loc7_ = 0.8;
         var _loc8_:Sprite = new Sprite();
         _loc8_.graphics.lineStyle(1,_loc5_,1,true);
         _loc8_.graphics.beginFill(_loc6_,_loc7_);
         _loc8_.graphics.drawRoundRectComplex(0,0,this.iconBitmap.width + notificationPadding + this.maintext.textWidth + notificationPadding,notificationHeight,4,4,4,4);
         _loc8_.graphics.endFill();
         addChild(_loc8_);
         this.setChildIndex(_loc8_,0);
      }
      
      private function applyGlow(param1:Number) : *
      {
         var _loc2_:GlowFilter = new GlowFilter();
         _loc2_.inner = false;
         _loc2_.color = param1;
         _loc2_.blurX = 3;
         _loc2_.blurY = 3;
         _loc2_.quality = BitmapFilterQuality.LOW;
         _loc2_.strength = 2;
         var _loc3_:GlowFilter = new GlowFilter();
         _loc3_.inner = false;
         _loc3_.color = param1;
         _loc3_.blurX = 11;
         _loc3_.blurY = 11;
         _loc3_.quality = BitmapFilterQuality.MEDIUM;
         _loc3_.strength = 0.9;
         this.iconBitmap.filters = [_loc2_,_loc3_];
      }
   }
}

