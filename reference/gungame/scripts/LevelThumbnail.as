// Readable reference copy - original obfuscated name: §_-A6§
package
{
   import adobe_images.PNGEncoder;
   import levels.LevelDataRaw;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Loader;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.utils.ByteArray;
   
   public class LevelThumbnail extends Sprite
   {
      
      private var _thumb:Bitmap;
      
      public function LevelThumbnail()
      {
         super();
      }
      
      public function showThumbnailFromHex(param1:String) : *
      {
         var loader:Loader = null;
         var completeHandler:Function = null;
         var thumbData:String = param1;
         completeHandler = function(param1:Event):void
         {
            _thumb = Bitmap(loader.content);
            addChild(_thumb);
            var _temp_1:* = _thumb;
            _thumb.scaleY = 2;
            _temp_1.scaleX = 2;
            dispatchEvent(new Event("thumbDrawn"));
         };
         var dataArray:Array = thumbData.split("");
         var ba:ByteArray = new ByteArray();
         var i:int = 0;
         while(i < dataArray.length)
         {
            ba[int(i * 0.5)] = "0x" + dataArray[i] + dataArray[i + 1];
            i += 2;
         }
         ba.position = 0;
         loader = new Loader();
         loader.contentLoaderInfo.addEventListener(Event.COMPLETE,completeHandler);
         loader.loadBytes(ba);
      }
      
      public function createThumbnailHex(param1:LevelDataRaw) : String
      {
         var xLo:Number;
         var xHi:Number;
         var yLo:Number;
         var yHi:Number;
         var jpgStream:ByteArray;
         var db:String;
         var i:int = 0;
         var s:String = null;
         var bmd:BitmapData = null;
         var _levelDataRaw:LevelDataRaw = param1;
         this.clearThumbnail();
         xLo = Infinity;
         xHi = 0;
         yLo = Infinity;
         yHi = 0;
         i = 0;
         while(i < _levelDataRaw.minimalBrickList.length)
         {
            if(_levelDataRaw.minimalBrickList[i].x < xLo)
            {
               xLo = Number(_levelDataRaw.minimalBrickList[i].x);
            }
            else if(_levelDataRaw.minimalBrickList[i].x > xHi)
            {
               xHi = Number(_levelDataRaw.minimalBrickList[i].x);
            }
            if(_levelDataRaw.minimalBrickList[i].y < yLo)
            {
               yLo = Number(_levelDataRaw.minimalBrickList[i].y);
            }
            else if(_levelDataRaw.minimalBrickList[i].y > yHi)
            {
               yHi = Number(_levelDataRaw.minimalBrickList[i].y);
            }
            i++;
         }
         try
         {
            bmd = new BitmapData(xHi - xLo,yHi - yLo,false,4285438897);
         }
         catch(e:Error)
         {
            return "";
         }
         this._thumb = new Bitmap(bmd);
         i = 0;
         while(i < _levelDataRaw.minimalMediumList.length)
         {
            try
            {
               this._thumb.bitmapData.setPixel(_levelDataRaw.minimalMediumList[i].x - xLo,_levelDataRaw.minimalMediumList[i].y - yLo,3695992);
            }
            catch(e:Error)
            {
            }
            i++;
         }
         i = 0;
         while(i < _levelDataRaw.minimalBrickList.length)
         {
            this._thumb.bitmapData.setPixel(_levelDataRaw.minimalBrickList[i].x - xLo,_levelDataRaw.minimalBrickList[i].y - yLo,7294228);
            i++;
         }
         i = 0;
         while(i < _levelDataRaw.minimalSceneryList.length)
         {
            try
            {
               this._thumb.bitmapData.setPixel(_levelDataRaw.minimalSceneryList[i].x - xLo,_levelDataRaw.minimalSceneryList[i].y - yLo,3570490);
            }
            catch(e:Error)
            {
            }
            i++;
         }
         if(Boolean(_levelDataRaw.flagBaseLocationArray[1]) && Boolean(_levelDataRaw.flagBaseLocationArray[1].x != -1) && _levelDataRaw.flagBaseLocationArray[1].y != -1)
         {
            try
            {
               this._thumb.bitmapData.setPixel(_levelDataRaw.flagBaseLocationArray[1].x - xLo,_levelDataRaw.flagBaseLocationArray[1].y - yLo,393471);
            }
            catch(e:Error)
            {
            }
         }
         if(Boolean(_levelDataRaw.flagBaseLocationArray[2]) && Boolean(_levelDataRaw.flagBaseLocationArray[2].x != -1) && _levelDataRaw.flagBaseLocationArray[2].y != -1)
         {
            try
            {
               this._thumb.bitmapData.setPixel(_levelDataRaw.flagBaseLocationArray[2].x - xLo,_levelDataRaw.flagBaseLocationArray[2].y - yLo,16318464);
            }
            catch(e:Error)
            {
            }
         }
         jpgStream = PNGEncoder.encode(this._thumb.bitmapData);
         db = "";
         jpgStream.position = 0;
         i = 0;
         while(i < jpgStream.length)
         {
            s = jpgStream.readUnsignedByte().toString(16);
            s = s.length < 2 ? "0" + s : s;
            db += s;
            i++;
         }
         this.showThumbnailFromHex(db);
         return db;
      }
      
      private function clearThumbnail() : *
      {
         if(this._thumb)
         {
            removeChild(this._thumb);
            this._thumb = null;
         }
      }
   }
}

