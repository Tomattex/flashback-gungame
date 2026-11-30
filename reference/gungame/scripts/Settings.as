// Readable reference copy - original obfuscated name: Settings
package
{
   import flash.media.SoundMixer;
   import flash.media.SoundTransform;
   import flash.net.SharedObject;
   
   public class Settings
   {
      
      public static var particleDetailLevel:Number = 2;
      
      public static var goreEnabled:Boolean = true;
      
      public static var unusedSettingFlag:Boolean = false;
      
      public static var ambientMusicLevel:Number = 0.22;
      
      public static var windParticlesEnabled:Boolean = true;
      
      public static var masterVolume:Number = 1;
      
      public static var showFps:Boolean = false;
      
      public static var $backgroundAnimation:Boolean = true;
      
      public static var $upKey:Number = 87;
      
      public static var $downKey:Number = 32;
      
      public static var $leftKey:Number = 65;
      
      public static var $rightKey:Number = 68;
      
      public static var $reloadKey:Number = 82;
      
      public static var $changeWeaponKey:Number = 81;
      
      public static var $shopKey:Number = 66;
      
      public static var $chatKey:Number = 13;
      
      public static var $tabKey:Number = 9;
      
      public static var $editKey:Number = 69;
      
      public static var $gridKey:Number = 71;
      
      public static var $lightingKey:Number = 75;
      
      public static var $saveKey:Number = 85;
      
      public static var $selectBlockKey:Number = 70;
      
      public function Settings()
      {
         super();
      }
      
      public static function saveSettings() : *
      {
         var _loc1_:SharedObject = SharedObject.getLocal("gungame/settings","/");
         _loc1_.data.settingsToLoad = true;
         _loc1_.data.particleLevel = particleDetailLevel;
         _loc1_.data.gore = goreEnabled;
         _loc1_.data.ambientMusicVolume = ambientMusicLevel;
         _loc1_.data.windParticles = windParticlesEnabled;
         _loc1_.data.globalVolume = masterVolume;
         _loc1_.data.displayFps = showFps;
         _loc1_.data.backgroundAnimation = $backgroundAnimation;
         _loc1_.data.upKey = $upKey;
         _loc1_.data.downKey = $downKey;
         _loc1_.data.leftKey = $leftKey;
         _loc1_.data.rightKey = $rightKey;
         _loc1_.data.reloadKey = $reloadKey;
         _loc1_.data.changeWeaponKey = $changeWeaponKey;
         _loc1_.data.shopKey = $shopKey;
         _loc1_.data.chatKey = $chatKey;
         _loc1_.data.tabKey = $tabKey;
         _loc1_.data.editKey = $editKey;
         _loc1_.data.gridKey = $gridKey;
         _loc1_.data.lightingKey = $lightingKey;
         _loc1_.data.saveKey = $saveKey;
         _loc1_.data.selectBlockKey = $selectBlockKey;
         _loc1_.flush();
      }
      
      public static function clearSavedSettings() : *
      {
         var _loc1_:SharedObject = SharedObject.getLocal("gungame/settings","/");
         _loc1_.clear();
      }
      
      public static function loadSettings() : *
      {
         var _loc1_:SharedObject = SharedObject.getLocal("gungame/settings","/");
         if(_loc1_.data.settingsToLoad)
         {
            try
            {
               particleDetailLevel = _loc1_.data.particleLevel;
            }
            catch(e:Error)
            {
            }
            try
            {
               goreEnabled = _loc1_.data.gore;
            }
            catch(e:Error)
            {
            }
            try
            {
               ambientMusicLevel = _loc1_.data.ambientMusicVolume;
            }
            catch(e:Error)
            {
            }
            try
            {
               windParticlesEnabled = _loc1_.data.windParticles;
            }
            catch(e:Error)
            {
            }
            try
            {
               masterVolume = _loc1_.data.globalVolume;
               SoundMixer.soundTransform = new SoundTransform(masterVolume);
            }
            catch(e:Error)
            {
            }
            try
            {
               showFps = _loc1_.data.displayFps;
            }
            catch(e:Error)
            {
            }
            try
            {
               if(_loc1_.data.hasOwnProperty("backgroundAnimation"))
               {
                  $backgroundAnimation = _loc1_.data.backgroundAnimation;
               }
            }
            catch(e:Error)
            {
            }
            if(_loc1_.data.hasOwnProperty("upKey"))
            {
               $upKey = _loc1_.data.upKey;
            }
            if(_loc1_.data.hasOwnProperty("downKey"))
            {
               $downKey = _loc1_.data.downKey;
            }
            if(_loc1_.data.hasOwnProperty("leftKey"))
            {
               $leftKey = _loc1_.data.leftKey;
            }
            if(_loc1_.data.hasOwnProperty("rightKey"))
            {
               $rightKey = _loc1_.data.rightKey;
            }
            if(_loc1_.data.hasOwnProperty("reloadKey"))
            {
               $reloadKey = _loc1_.data.reloadKey;
            }
            if(_loc1_.data.hasOwnProperty("changeWeaponKey"))
            {
               $changeWeaponKey = _loc1_.data.changeWeaponKey;
            }
            if(_loc1_.data.hasOwnProperty("shopKey"))
            {
               $shopKey = _loc1_.data.shopKey;
            }
            if(_loc1_.data.hasOwnProperty("chatKey"))
            {
               $chatKey = _loc1_.data.chatKey;
            }
            if(_loc1_.data.hasOwnProperty("tabKey"))
            {
               $tabKey = _loc1_.data.tabKey;
            }
            if(_loc1_.data.hasOwnProperty("editKey"))
            {
               $editKey = _loc1_.data.editKey;
            }
            if(_loc1_.data.hasOwnProperty("gridKey"))
            {
               $gridKey = _loc1_.data.gridKey;
            }
            if(_loc1_.data.hasOwnProperty("lightingKey"))
            {
               $lightingKey = _loc1_.data.lightingKey;
            }
            if(_loc1_.data.hasOwnProperty("selectBlockKey"))
            {
               $selectBlockKey = _loc1_.data.selectBlockKey;
            }
            if(_loc1_.data.hasOwnProperty("saveKey"))
            {
               $saveKey = _loc1_.data.saveKey;
            }
         }
      }
   }
}

