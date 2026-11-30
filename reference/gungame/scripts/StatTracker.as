// Readable reference copy - original obfuscated name: §_-O§
package
{
   import com.google.analytics.AnalyticsTracker;
   import com.google.analytics.GATracker;
   import flash.display.DisplayObject;
   import flash.net.SharedObject;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.utils.getTimer;
   
   public class StatTracker
   {
      
      public var tracker:AnalyticsTracker;
      
      public var newUser:Boolean;
      
      public var newUserProgressSteps:Array;
      
      public var isNewgroundsDomain:Boolean;
      
      private var metricsSessionID:Number;
      
      public function StatTracker(param1:DisplayObject)
      {
         super();
         this.tracker = new GATracker(param1,"UA-47882935-3","AS3");
         this.tracker.trackEvent("Game Loaded","Game Loaded","Game Loaded");
         var _loc2_:SharedObject = SharedObject.getLocal("gungame/newuser","/");
         if(Boolean(_loc2_.data.playedBefore) || GunGameMain.domain != "uploads.ungrounded.net")
         {
            this.newUser = false;
         }
         else
         {
            this.newUser = true;
            _loc2_.data.playedBefore = true;
            _loc2_.flush();
         }
         if(GunGameMain.domain == "uploads.ungrounded.net")
         {
            this.isNewgroundsDomain = true;
         }
         else
         {
            this.isNewgroundsDomain = false;
         }
         this.newUserProgressSteps = new Array();
         this.newUserProgressSteps[0] = {
            "sent":false,
            "description":"S1: Tut Start"
         };
         this.newUserProgressSteps[1] = {
            "sent":false,
            "description":"S2: Player Active"
         };
         this.newUserProgressSteps[2] = {
            "sent":false,
            "description":"S3: WASD Understood"
         };
         this.newUserProgressSteps[3] = {
            "sent":false,
            "description":"S4: Pre Bridge"
         };
         this.newUserProgressSteps[4] = {
            "sent":false,
            "description":"S5: Post Bridge"
         };
         this.newUserProgressSteps[5] = {
            "sent":false,
            "description":"Main Menu Opened"
         };
         this.newUserProgressSteps[6] = {
            "sent":false,
            "description":"Game Joined"
         };
         this.newUserProgressSteps[7] = {
            "sent":false,
            "description":"Game Created"
         };
         this.newUserProgressSteps[8] = {
            "sent":false,
            "description":"Registered"
         };
         this.newUserProgressSteps[9] = {
            "sent":false,
            "description":"MP Kill"
         };
      }
      
      public function trackAccountCreated() : *
      {
         this.tracker.trackEvent("Account Created","Account Created","Account Created");
      }
      
      public function trackNUST(param1:String) : *
      {
         if(this.newUser)
         {
            this.tracker.trackEvent("NUST",param1,param1);
         }
      }
      
      public function trackNUP(param1:Number) : *
      {
         if(this.newUser)
         {
            if(this.newUserProgressSteps[param1].sent == false)
            {
               this.tracker.trackEvent("NUP",this.newUserProgressSteps[param1].description,this.newUserProgressSteps[param1].description);
               this.newUserProgressSteps[param1].sent = true;
            }
         }
      }
      
      public function trackLevelUp(param1:Number) : *
      {
         this.tracker.trackEvent("LevelUp",String(param1),String(param1));
      }
      
      public function trackItemUnlocked(param1:String) : *
      {
         this.tracker.trackEvent("ItemUnlocked",param1,param1);
      }
      
      public function trackMilestone(param1:String) : *
      {
         var _loc2_:URLLoader = null;
         var _loc3_:URLRequest = null;
         var _loc4_:URLVariables = null;
         if(this.isNewgroundsDomain)
         {
            if(!this.metricsSessionID)
            {
               this.metricsSessionID = Math.round(Math.random() * 100000);
            }
            _loc2_ = new URLLoader();
            _loc3_ = new URLRequest("http://www.multiplayer.gg/gungame/scripts/metrics.php");
            _loc4_ = new URLVariables();
            _loc2_.dataFormat = URLLoaderDataFormat.VARIABLES;
            _loc3_.method = URLRequestMethod.POST;
            _loc4_.anticache = String(Math.random() * 100000);
            _loc4_.time = getTimer();
            _loc4_.sessionid = this.metricsSessionID;
            _loc4_.message = param1;
            _loc3_.data = _loc4_;
            _loc2_.load(_loc3_);
         }
      }
   }
}

