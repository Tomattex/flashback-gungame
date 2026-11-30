// Readable reference copy - original obfuscated name: ui.SurvivalScoreBox
package ui
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1333")]
   public class SurvivalScoreBox extends MovieClip
   {
      
      public var score3:TextField;
      
      public var name12:TextField;
      
      public var score10:TextField;
      
      public var score4:TextField;
      
      public var name1:TextField;
      
      public var score11:TextField;
      
      public var score5:TextField;
      
      public var name2:TextField;
      
      public var score12:TextField;
      
      public var score6:TextField;
      
      public var name3:TextField;
      
      public var score7:TextField;
      
      public var name4:TextField;
      
      public var score8:TextField;
      
      public var name5:TextField;
      
      public var score9:TextField;
      
      public var name6:TextField;
      
      public var button:MenuButton;
      
      public var name7:TextField;
      
      public var name8:TextField;
      
      public var name9:TextField;
      
      public var score1:TextField;
      
      public var name10:TextField;
      
      public var score2:TextField;
      
      public var name11:TextField;
      
      public function SurvivalScoreBox()
      {
         super();
         this.loadWeeklySurvivalScores();
      }
      
      public function loadWeeklySurvivalScores() : *
      {
         var myTextLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myTextLoader.load(request);
         };
         myTextLoader = new URLLoader();
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/weeksurvivalscores.txt");
         myTextLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myTextLoader.addEventListener(Event.COMPLETE,this.onWeeklySurvivalScoresLoaded);
         myTextLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
         myTextLoader.load(request);
      }
      
      private function onWeeklySurvivalScoresLoaded(param1:Event) : void
      {
         var _loc3_:* = undefined;
         var _loc2_:Object = param1.target.data;
         _loc3_ = 1;
         while(_loc3_ <= 12)
         {
            this["name" + _loc3_].text = "";
            this["score" + _loc3_].text = "";
            _loc3_++;
         }
         _loc3_ = 1;
         while(_loc3_ < _loc2_["cant"])
         {
            this["name" + _loc3_].text = _loc2_["username" + _loc3_];
            this["score" + _loc3_].text = _loc2_["score" + _loc3_];
            _loc3_++;
         }
      }
   }
}

