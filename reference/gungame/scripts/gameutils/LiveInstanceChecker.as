// Readable reference copy - original obfuscated name: §_-Zb§.§_-V5§
package gameutils
{
   import flash.net.SharedObject;
   import flash.utils.setInterval;
   
   public class LiveInstanceChecker
   {
      
      public static var localMachineKey:String;
      
      public static var localLiveKey:String;
      
      public static var otherLiveKeys:Array;
      
      public static var isStatSavingBlocked:Boolean = false;
      
      private var _liveSharedObject:SharedObject;
      
      private var _machineSharedObject:SharedObject;
      
      private var liveKeyPollInterval:*;
      
      private var unusedLiveCheckerVar:*;
      
      public function LiveInstanceChecker()
      {
         super();
      }
      
      public static function isLocalInstanceKey(param1:String) : Boolean
      {
         var _loc2_:* = 0;
         while(_loc2_ < otherLiveKeys.length)
         {
            if(otherLiveKeys[_loc2_] == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      public function initialize() : *
      {
         otherLiveKeys = new Array();
         localLiveKey = GUID.create();
         this._liveSharedObject = SharedObject.getLocal("gungame/live","/");
         this._liveSharedObject.data.livekey = localLiveKey;
         this._liveSharedObject.flush();
         this.liveKeyPollInterval = setInterval(this.pollLiveKey,5000 + Math.random() * 5000);
         this._machineSharedObject = SharedObject.getLocal("gungame/machine","/");
         if(Boolean(this._machineSharedObject.data) && Boolean(this._machineSharedObject.data.machinekey))
         {
            localMachineKey = this._machineSharedObject.data.machinekey;
         }
         else
         {
            localMachineKey = GUID.create();
            this._machineSharedObject.data.machinekey = localMachineKey;
            this._machineSharedObject.flush();
         }
      }
      
      private function pollLiveKey() : *
      {
         var _loc1_:String = null;
         this._liveSharedObject = null;
         this._liveSharedObject = SharedObject.getLocal("gungame/live","/");
         if(Boolean(this._liveSharedObject.data) && Boolean(this._liveSharedObject.data.livekey))
         {
            _loc1_ = this._liveSharedObject.data.livekey;
            if(_loc1_ != localLiveKey)
            {
               if(!isLocalInstanceKey(_loc1_))
               {
                  otherLiveKeys.push(_loc1_);
               }
            }
         }
         else
         {
            isStatSavingBlocked = true;
         }
         this._liveSharedObject.data.livekey = localLiveKey;
         this._liveSharedObject.flush();
      }
   }
}

