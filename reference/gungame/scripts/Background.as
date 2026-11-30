// Readable reference copy - original obfuscated name: Background
package
{
   import gskinner_geom.ColorMatrix;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class Background extends Sprite
   {
      
      public static var parallaxDivisor:Number = 2;
      
      private var _bitmap1a:Bitmap;
      
      private var _bitmap2a:Bitmap;
      
      private var _bitmap3a:Bitmap;
      
      private var _bitmap1b:Bitmap;
      
      private var _bitmap2b:Bitmap;
      
      private var _bitmap3b:Bitmap;
      
      private var _bitmap1c:Bitmap;
      
      private var _bitmap2c:Bitmap;
      
      private var _bitmap3c:Bitmap;
      
      private var bgTileWidth:Number;
      
      private var bgTileHeight:Number;
      
      private var bgUnusedOffset:Point = new Point(0,0);
      
      private var lightingColorMatrix:ColorMatrix = new ColorMatrix();
      
      public function Background(param1:BitmapData)
      {
         super();
         this.buildBackgroundTiles(param1);
      }
      
      public function changeBackground(param1:BitmapData) : *
      {
         this.removeBackgroundTiles();
         this.buildBackgroundTiles(param1);
      }
      
      public function changeLighting(param1:Number) : *
      {
         var _loc2_:Number = NaN;
         this.filters = [];
         if(param1 == 0)
         {
            this.changeBackground(new BitmapBackgroundNight());
            _loc2_ = 0;
         }
         else if(param1 == 1)
         {
            this.changeBackground(new BitmapBackgroundDay());
            _loc2_ = 0;
         }
         else if(param1 == 2)
         {
            this.changeBackground(new BitmapBackgroundDay());
            _loc2_ = -50;
         }
         this.lightingColorMatrix = new ColorMatrix();
         this.lightingColorMatrix.adjustBrightness(_loc2_);
         this.filters = [new ColorMatrixFilter(this.lightingColorMatrix)];
      }
      
      private function removeBackgroundTiles() : *
      {
         removeChild(this._bitmap1a);
         removeChild(this._bitmap1b);
         removeChild(this._bitmap1c);
         removeChild(this._bitmap2a);
         removeChild(this._bitmap2b);
         removeChild(this._bitmap2c);
         removeChild(this._bitmap3a);
         removeChild(this._bitmap3b);
         removeChild(this._bitmap3c);
         this._bitmap1a = null;
         this._bitmap1b = null;
         this._bitmap1c = null;
         this._bitmap2a = null;
         this._bitmap2b = null;
         this._bitmap2c = null;
         this._bitmap3a = null;
         this._bitmap3b = null;
         this._bitmap3c = null;
      }
      
      private function buildBackgroundTiles(param1:BitmapData) : *
      {
         this._bitmap1a = new Bitmap(param1);
         this._bitmap1b = new Bitmap(ChazTools.flipBitmapData(param1,"x"));
         this._bitmap1c = new Bitmap(param1);
         this._bitmap2a = new Bitmap(ChazTools.flipBitmapData(param1,"y"));
         this._bitmap2b = new Bitmap(ChazTools.flipBitmapData(ChazTools.flipBitmapData(param1,"x"),"y"));
         this._bitmap2c = new Bitmap(ChazTools.flipBitmapData(param1,"y"));
         this._bitmap3a = new Bitmap(param1);
         this._bitmap3b = new Bitmap(ChazTools.flipBitmapData(param1,"x"));
         this._bitmap3c = new Bitmap(param1);
         this.bgTileWidth = param1.width;
         this.bgTileHeight = param1.height;
         addChild(this._bitmap1a);
         addChild(this._bitmap1b);
         addChild(this._bitmap1c);
         addChild(this._bitmap2a);
         addChild(this._bitmap2b);
         addChild(this._bitmap2c);
         addChild(this._bitmap3a);
         addChild(this._bitmap3b);
         addChild(this._bitmap3c);
         this._bitmap1b.x = this.bgTileWidth;
         this._bitmap1c.x = this.bgTileWidth * 2;
         this._bitmap2a.y = this.bgTileHeight;
         this._bitmap2b.x = this.bgTileWidth;
         this._bitmap2b.y = this.bgTileHeight;
         this._bitmap2c.x = this.bgTileWidth * 2;
         this._bitmap2c.y = this.bgTileHeight;
         this._bitmap3a.y = this.bgTileHeight * 2;
         this._bitmap3b.y = this.bgTileHeight * 2;
         this._bitmap3b.x = this.bgTileWidth;
         this._bitmap3c.y = this.bgTileHeight * 2;
         this._bitmap3c.x = this.bgTileWidth * 2;
         this.cacheAsBitmap = true;
      }
      
      public function newCameraPosition(param1:Point) : *
      {
         if(!Settings.$backgroundAnimation)
         {
            return;
         }
         var _loc2_:Number = param1.x / parallaxDivisor;
         var _loc3_:Number = param1.y / parallaxDivisor;
         if(_loc2_ < 0)
         {
            _loc2_ += this.bgTileWidth * 2 * Math.ceil(Math.abs(_loc2_ / (this.bgTileWidth * 2)));
         }
         if(_loc3_ < 0)
         {
            _loc3_ += this.bgTileHeight * 2 * Math.ceil(Math.abs(_loc3_ / (this.bgTileHeight * 2)));
         }
         this.scrollRect = new Rectangle(_loc2_ % (this.bgTileWidth * 2),_loc3_ % (this.bgTileHeight * 2),StageSize.stageWidth,StageSize.fullStageHeight);
      }
   }
}

