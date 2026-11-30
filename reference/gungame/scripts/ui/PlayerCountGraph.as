// Readable reference copy - original obfuscated name: ui.§_-ef§
package ui
{
   import network.NetworkEngine;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.text.TextField;
   import flash.utils.getTimer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1340")]
   public class PlayerCountGraph extends MovieClip
   {
      
      public var graphMaxText:TextField;
      
      public var graphUnusedText:TextField;
      
      private var graphBitmap:Bitmap;
      
      public var lastGraphUpdateTime:Number = 0;
      
      public function PlayerCountGraph()
      {
         super();
         this.loadPlayerCountHistory();
      }
      
      private function gotPlayerCountData(param1:Object) : *
      {
         this.lastGraphUpdateTime = getTimer();
         var _loc2_:Array = new Array();
         var _loc3_:Number = 0;
         var _loc4_:* = 0;
         while(_loc4_ < param1.cant)
         {
            _loc2_[_loc4_] = Number(param1["players" + _loc4_]);
            if(_loc2_[_loc4_] > _loc3_)
            {
               _loc3_ = Number(_loc2_[_loc4_]);
            }
            _loc4_++;
         }
         _loc3_ = Math.ceil(_loc3_ / 10) * 10;
         this.drawPlayerCountGraph(_loc2_,_loc3_);
      }
      
      private function drawPlayerCountGraph(param1:Array, param2:Number) : *
      {
         var _loc3_:Number = NaN;
         var _loc5_:* = undefined;
         if(this.graphBitmap)
         {
            removeChild(this.graphBitmap);
            this.graphBitmap = null;
         }
         this.graphBitmap = new Bitmap(new BitmapData(96,50,true,0));
         this.graphBitmap.bitmapData.lock();
         var _loc4_:* = 0;
         while(_loc4_ < param1.length && _loc4_ < 96)
         {
            _loc3_ = param1[_loc4_] / param2;
            _loc5_ = 0;
            while(_loc5_ < Math.floor(_loc3_ * 50))
            {
               this.graphBitmap.bitmapData.setPixel32(96 - _loc4_,50 - _loc5_,2013265919);
               _loc5_++;
            }
            _loc4_++;
         }
         this.graphBitmap.bitmapData.unlock();
         this.graphBitmap.x = 0;
         this.graphBitmap.y = -1;
         addChild(this.graphBitmap);
         this.graphMaxText.text = String(param2);
      }
      
      public function loadPlayerCountHistory() : void
      {
         var randomShit:Number;
         var request:URLRequest;
         var variables:URLVariables;
         var onDataLoad:Function = null;
         var loaderIOErrorHandler:Function = null;
         onDataLoad = function(param1:Event):*
         {
            gotPlayerCountData(param1.target.data);
         };
         loaderIOErrorHandler = function(param1:Error):*
         {
         };
         var myLoader:URLLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest(NetworkEngine.SCRIPTS_URL + "getplayercounthistory.php");
         request.method = URLRequestMethod.POST;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         request.data = variables;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,loaderIOErrorHandler);
      }
   }
}

