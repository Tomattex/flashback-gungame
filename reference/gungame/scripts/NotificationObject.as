// Readable reference copy - original obfuscated name: NotificationObject
package
{
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import weapons.WeaponGroups;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1016")]
   public class NotificationObject extends MovieClip
   {
      
      public static var notificationPadding:Number = 5;
      
      public static var notificationHeight:Number = 32;
      
      public var killerText:TextField;
      
      public var victimText:TextField;
      
      private var iconBitmap:Bitmap;
      
      public var expiryTime:Number;
      
      public function NotificationObject(param1:String, param2:String, param3:Class, param4:Boolean, param5:Number)
      {
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         super();
         if(param1 != "suicide696969")
         {
            this.killerText.htmlText = param1;
         }
         else
         {
            this.killerText.htmlText = "";
         }
         this.victimText.htmlText = param2;
         this.expiryTime = param5;
         var _loc6_:Array = [param3];
         this.iconBitmap = new Bitmap(new _loc6_[0].$icon());
         this.applyGlow(WeaponGroups.GROUP_COLOURS[param3.$group]);
         addChild(this.iconBitmap);
         this.killerText.x = notificationPadding;
         this.killerText.y = (notificationHeight - this.killerText.height) / 2;
         this.iconBitmap.x = notificationPadding + this.killerText.textWidth + notificationPadding;
         this.iconBitmap.y = (notificationHeight - this.iconBitmap.height) / 2;
         this.victimText.x = notificationPadding + this.killerText.textWidth + notificationPadding + this.iconBitmap.width;
         this.victimText.y = (notificationHeight - this.victimText.height) / 2;
         if(param4)
         {
            _loc7_ = 0;
            _loc8_ = 1909027;
            _loc9_ = 0.8;
         }
         else
         {
            _loc7_ = 0;
            _loc8_ = 1909027;
            _loc9_ = 0.8;
         }
         var _loc10_:Sprite = new Sprite();
         _loc10_.graphics.lineStyle(1,_loc7_,1,true);
         _loc10_.graphics.beginFill(_loc8_,_loc9_);
         _loc10_.graphics.drawRoundRectComplex(0,0,notificationPadding + this.killerText.textWidth + notificationPadding + this.iconBitmap.width + this.victimText.textWidth + notificationPadding,notificationHeight,4,4,4,4);
         _loc10_.graphics.endFill();
         addChild(_loc10_);
         this.setChildIndex(_loc10_,0);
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

