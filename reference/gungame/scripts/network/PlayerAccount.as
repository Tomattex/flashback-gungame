// Readable reference copy - original obfuscated name: §_-hn§.§_-ZD§
package network
{
   import clock.*;
   import gameutils.LiveInstanceChecker;
   import adobe_crypto.MD5;
   import events.EnergyEvent;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.TimerEvent;
   import flash.net.SharedObject;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.utils.Timer;
   import flash.utils.clearInterval;
   import flash.utils.getTimer;
   import flash.utils.setInterval;
   
   public class PlayerAccount extends EventDispatcher
   {
      
      public static var SK:String = "2s5v8igq";
      
      public static var regularUpdateDelay:Number = 60000;
      
      public static var maxEnergyIncome:Number = 500;
      
      public static var xpPerSecondaryCurrency:Number = 10;
      
      private var _playerStats:PlayerStats;
      
      private var _password:ProtectedString = new ProtectedString();
      
      private var _username:ProtectedString = new ProtectedString();
      
      public var loggedIn:Boolean = false;
      
      private var _regularUpdateTimer:Timer;
      
      private var minsPlayedAtLastSave:Number;
      
      private var minsPlayedAtLastSessionLog:Number;
      
      private var _sessionID:Number;
      
      private var unusedAccountInterval:*;
      
      private var _dailyLimitInterval:*;
      
      private var isSaveQueued:Boolean = false;
      
      private var updateTickCount:Number = 0;
      
      private var energyClock:Clock;
      
      private var secondsUntilEnergyTick:Number = 59;
      
      private var dailyXpAllowance:Number = 1500;
      
      public var secondsUntilDailyReset:Number = 999;
      
      public function PlayerAccount(param1:PlayerStats)
      {
         super();
         this._playerStats = param1;
         this._regularUpdateTimer = new Timer(regularUpdateDelay);
         this._regularUpdateTimer.addEventListener(TimerEvent.TIMER,this.onRegularUpdateTimer);
         this.energyClock = new Clock();
         this.energyClock.syncToSystemTime();
         this.energyClock.setRealTimeRate();
         this.energyClock.addEventListener(ClockEvent.CHANGE,this.onEnergyClockTick);
      }
      
      public function queueSave() : *
      {
         this.isSaveQueued = true;
      }
      
      public function saveAccountToServer() : *
      {
         var urlvars:URLVariables;
         var loader:URLLoader = null;
         var urlreq:URLRequest = null;
         var handleLoaderError:Function = null;
         var completed:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(urlreq);
         };
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
         };
         if(!this.loggedIn)
         {
            return;
         }
         if(!this._playerStats.userID)
         {
            return;
         }
         if(!this._password.real)
         {
            throw new Error("Cannot save " + this._username.real + "\'s data to server, don\'t have the password!");
         }
         if(LiveInstanceChecker.isStatSavingBlocked)
         {
            return;
         }
         loader = new URLLoader();
         urlreq = new URLRequest("http://www.multiplayer.gg/gungame/scripts/account6.php");
         urlvars = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.GET;
         urlvars.task = 3;
         urlvars.anticache = String(Math.random() * 100000000);
         urlvars.userid = this._playerStats.userID;
         urlvars.password = this._password.real;
         urlvars.xp = this._playerStats.xp;
         urlvars.level = this._playerStats.level;
         urlvars.prestige = this._playerStats.prestige;
         urlvars.currentsetup = this._playerStats.currentSetup.toString();
         urlvars.tempitems = this._playerStats.unlocks.tempItemsString;
         urlvars.permitems = "";
         urlvars.primarycurrency = this._playerStats.primaryCurrency;
         urlvars.secondarycurrency = this._playerStats.secondaryCurrency;
         urlvars.minsplayed = this._playerStats.minsPlayed;
         urlvars.survivalscore = this._playerStats.currentSurvivalScore;
         urlvars.totalxp = this._playerStats.totalXp;
         urlvars.xpforclan = this._playerStats.xpForClan;
         urlvars.hashstring = MD5.hash(String(this._playerStats.userID) + String(this._password.real) + String(this._playerStats.xp) + String(this._playerStats.level) + String(this._playerStats.prestige) + this._playerStats.currentSetup.toString() + this._playerStats.unlocks.tempItemsString + String("") + String(this._playerStats.primaryCurrency) + String(this._playerStats.secondaryCurrency) + String(this._playerStats.minsPlayed) + String(this._playerStats.currentSurvivalScore) + String(this._playerStats.totalXp) + String(this._playerStats.xpForClan) + String(ChazTools.SK));
         this._playerStats.xpForClan = 0;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
         this.minsPlayedAtLastSave = this._playerStats.minsPlayed;
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function login(param1:String, param2:String, param3:Function = null) : *
      {
         var urlvars:URLVariables;
         var loader:URLLoader = null;
         var urlreq:URLRequest = null;
         var handleLoaderError:Function = null;
         var completed:Function = null;
         var usernameOrEmail:String = param1;
         var password:String = param2;
         var callbackFunction:Function = param3;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(urlreq);
         };
         completed = function(param1:Event):void
         {
            var loader2:URLLoader = null;
            var test:Number = NaN;
            var tempCount:Number = NaN;
            var i:* = undefined;
            var varname:String = null;
            var event:Event = param1;
            if(checkServerReponseHash(event) == true)
            {
               loader2 = URLLoader(event.target);
               if(loader2.data.code == "login_success")
               {
                  loggedIn = true;
                  _regularUpdateTimer.start();
                  _playerStats.userID = loader2.data.id;
                  _username.real = loader2.data.username;
                  _playerStats.xp = loader2.data.xp;
                  _playerStats.level = loader2.data.level;
                  _playerStats.prestige = loader2.data.prestige;
                  _playerStats.primaryCurrency = loader2.data.primarycurrency;
                  _playerStats.secondaryCurrency = loader2.data.secondarycurrency;
                  _playerStats.currentSetup.fromString(loader2.data.currentsetup);
                  _playerStats.minsPlayed = loader2.data.minsplayed;
                  _playerStats.energyBank = loader2.data.energybank;
                  _playerStats.energyIncome = loader2.data.energyincome;
                  _playerStats.clanID = Number(loader2.data.clanid);
                  _playerStats.clanName = ChazTools.phpUnescape(loader2.data.clanname);
                  _playerStats.clanTag = ChazTools.phpUnescape(loader2.data.clantag);
                  _playerStats.clanEmblem = loader2.data.clanemblem;
                  _playerStats.xpClanContribution = Number(loader2.data.clancontribution);
                  _sessionID = Number(loader2.data.sessionid);
                  test = getTimer() + (Number(loader2.data.secondstoreset) + 60) * 1000;
                  _playerStats.limitResetTime = test;
                  _playerStats.totalXp = loader2.data.totalxp;
                  _playerStats.todaysMaxXp = loader2.data.todaysmaxxp;
                  _playerStats.xpClanRatio = loader2.data.clanratio;
                  dispatchEvent(new EnergyEvent(EnergyEvent.ENERGY_INITIAL_VALUES,_playerStats.energyIncome,_playerStats.energyBank,59,0));
                  tempCount = Number(loader2.data.tc);
                  i = 0;
                  while(i < tempCount)
                  {
                     varname = loader2.data["ti" + i];
                     try
                     {
                        _playerStats.unlocks.addUnlockedItem(varname);
                     }
                     catch(e:Error)
                     {
                     }
                     i++;
                  }
                  _playerStats.addXP(0);
                  _dailyLimitInterval = setInterval(checkDailyLimitTime,1000);
               }
               callbackFunction(loader2.data.code);
            }
            else
            {
               callbackFunction("hash_failed");
            }
         };
         this._password.real = password;
         loader = new URLLoader();
         urlreq = new URLRequest("http://www.multiplayer.gg/gungame/scripts/account6.php");
         urlvars = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.TEXT;
         urlreq.method = URLRequestMethod.GET;
         urlvars.task = 1;
         urlvars.anticache = String(Math.random() * 100000000);
         urlvars.usernameoremail = usernameOrEmail;
         urlvars.password = password;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      public function register(param1:String, param2:String, param3:String, param4:Function, param5:Boolean) : *
      {
         var urlvars:URLVariables;
         var loader:URLLoader = null;
         var urlreq:URLRequest = null;
         var handleLoaderError:Function = null;
         var completed:Function = null;
         var emptyStats:PlayerStats = null;
         var username:String = param1;
         var email:String = param2;
         var password:String = param3;
         var callbackFunction:Function = param4;
         var remember:Boolean = param5;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(urlreq);
         };
         completed = function(param1:Event):void
         {
            var _loc3_:SharedObject = null;
            var _loc2_:URLLoader = URLLoader(param1.target);
            if(_loc2_.data.code == "register_success")
            {
               loggedIn = true;
               _regularUpdateTimer.start();
               _playerStats.userID = Number(_loc2_.data.userid);
               _playerStats.limitResetTime = getTimer() + (Number(_loc2_.data.secondstoreset) + 60) * 1000;
               _username.real = _loc2_.data.username;
               if(remember)
               {
                  _loc3_ = SharedObject.getLocal("gungame/login","/");
                  _loc3_.data.loginusername = username;
                  _loc3_.data.loginpassword = password;
                  _loc3_.flush();
               }
               _dailyLimitInterval = setInterval(checkDailyLimitTime,1000);
            }
            callbackFunction(_loc2_.data.code);
         };
         this._password.real = password;
         if(this.loggedIn)
         {
            throw new Error("Can\'t register, we\'re already logged in!");
         }
         loader = new URLLoader();
         urlreq = new URLRequest("http://www.multiplayer.gg/gungame/scripts/account6.php");
         urlvars = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.GET;
         urlvars.task = 2;
         urlvars.username = username;
         urlvars.email = email;
         urlvars.password = password;
         urlvars.randomshit = Math.random() * 9999999;
         if(!LiveInstanceChecker.isStatSavingBlocked)
         {
            urlvars.xp = this._playerStats.xp;
            urlvars.level = this._playerStats.level;
            urlvars.prestige = this._playerStats.prestige;
            urlvars.currentsetup = this._playerStats.currentSetup.toString();
            urlvars.tempitems = this._playerStats.unlocks.tempItemsString;
            urlvars.primarycurrency = this._playerStats.primaryCurrency;
            urlvars.minsplayed = this._playerStats.minsPlayed;
            urlvars.survivalscore = this._playerStats.currentSurvivalScore;
            urlvars.totalxp = this._playerStats.totalXp;
            urlvars.hashstring = MD5.hash(String(username) + String(password) + String(this._playerStats.xp) + String(this._playerStats.level) + String(this._playerStats.prestige) + this._playerStats.currentSetup.toString() + this._playerStats.unlocks.tempItemsString + String(this._playerStats.primaryCurrency) + String(this._playerStats.minsPlayed) + String(this._playerStats.currentSurvivalScore) + String(this._playerStats.totalXp) + String(ChazTools.SK));
         }
         else
         {
            emptyStats = new PlayerStats();
            urlvars.xp = emptyStats.xp;
            urlvars.level = emptyStats.level;
            urlvars.prestige = emptyStats.prestige;
            urlvars.currentsetup = emptyStats.currentSetup.toString();
            urlvars.tempitems = emptyStats.unlocks.tempItemsString;
            urlvars.primarycurrency = emptyStats.primaryCurrency;
            urlvars.minsplayed = emptyStats.minsPlayed;
            urlvars.survivalscore = emptyStats.currentSurvivalScore;
            urlvars.totalxp = emptyStats.totalXp;
            urlvars.hashstring = MD5.hash(String(username) + String(password) + String(emptyStats.xp) + String(emptyStats.level) + String(emptyStats.prestige) + emptyStats.currentSetup.toString() + emptyStats.unlocks.tempItemsString + String(emptyStats.primaryCurrency) + String(emptyStats.minsPlayed) + String(emptyStats.currentSurvivalScore) + String(emptyStats.totalXp) + String(ChazTools.SK));
         }
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function onRegularUpdateTimer(param1:TimerEvent) : *
      {
         ++this.updateTickCount;
         if(this.isSaveQueued || this.updateTickCount % 2 == 0 && this.minsPlayedAtLastSave != this._playerStats.minsPlayed)
         {
            this.isSaveQueued = false;
            this.saveAccountToServer();
         }
      }
      
      public function setUpAsGuest() : *
      {
         this._playerStats.energyIncome = 400;
         this.energyClock.startClock();
         dispatchEvent(new EnergyEvent(EnergyEvent.ENERGY_INITIAL_VALUES,this._playerStats.energyIncome,0,59,0));
      }
      
      private function onEnergyClockTick(param1:ClockEvent) : *
      {
         --this.secondsUntilEnergyTick;
         if(this.secondsUntilEnergyTick < 0)
         {
            this.secondsUntilEnergyTick = 59;
            this.incrementEnergyIncome();
         }
         dispatchEvent(new EnergyEvent(EnergyEvent.ENERGY_SECOND_TICK,this._playerStats.energyIncome,0,this.secondsUntilEnergyTick));
      }
      
      private function incrementEnergyIncome() : *
      {
         if(this._playerStats.energyIncome < maxEnergyIncome)
         {
            ++this._playerStats.energyIncome;
         }
      }
      
      public function collectEnergy() : *
      {
         var urlvars:URLVariables;
         var loader:URLLoader = null;
         var urlreq:URLRequest = null;
         var handleLoaderError:Function = null;
         var completed:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(urlreq);
         };
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
            if(_loc2_.data.code == "success")
            {
            }
         };
         this._playerStats.energyBank += this._playerStats.energyIncome;
         this._playerStats.energyIncome = 0;
         dispatchEvent(new EnergyEvent(EnergyEvent.ENERGY_INCOME_TO_STOCKPILE,0,this._playerStats.energyBank,0,0));
         if(!this.loggedIn)
         {
            return;
         }
         loader = new URLLoader();
         urlreq = new URLRequest("http://www.multiplayer.gg/gungame/scripts/account6.php");
         urlvars = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.GET;
         urlvars.task = 4;
         urlvars.anticache = String(Math.random() * 100000000);
         urlvars.username = this.userName;
         urlvars.password = this.password;
         urlvars.userid = this._playerStats.userID;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function continueSessionLog() : *
      {
         var urlvars:URLVariables;
         var loader:URLLoader = null;
         var urlreq:URLRequest = null;
         var handleLoaderError:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(urlreq);
         };
         if(this._playerStats.minsPlayed == this.minsPlayedAtLastSessionLog)
         {
            return;
         }
         this.minsPlayedAtLastSessionLog = this._playerStats.minsPlayed;
         loader = new URLLoader();
         urlreq = new URLRequest("http://www.multiplayer.gg/gungame/scripts/sessionlog.php");
         urlvars = new URLVariables();
         urlreq.method = URLRequestMethod.GET;
         urlvars.task = "continuesession";
         urlvars.anticache = String(Math.random() * 100000000);
         urlvars.sessionid = this._sessionID;
         urlreq.data = urlvars;
         loader.load(urlreq);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function startSessionLog() : *
      {
         var loader:URLLoader = null;
         var urlreq:URLRequest = null;
         var handleLoaderError:Function = null;
         var completed:Function = null;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            loader.load(urlreq);
         };
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
            _sessionID = _loc2_.data.sessionid;
         };
         loader = new URLLoader();
         urlreq = new URLRequest("http://www.multiplayer.gg/gungame/scripts/sessionlog.php");
         var urlvars:URLVariables = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.GET;
         urlvars.task = "newsession";
         urlvars.anticache = String(Math.random() * 100000000);
         urlvars.level = 1;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
         loader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function checkDailyLimitTime() : *
      {
         if(getTimer() > this._playerStats.limitResetTime)
         {
            this._playerStats.limitResetTime += 86400000;
            this._playerStats.todaysMaxXp = this._playerStats.totalXp + this.dailyXpAllowance;
         }
         this.secondsUntilDailyReset = Math.floor((this._playerStats.limitResetTime - getTimer()) / 1000);
      }
      
      public function get userName() : String
      {
         return this._username.real;
      }
      
      public function set userName(param1:String) : *
      {
         this._username.real = param1;
      }
      
      public function get playerStats() : *
      {
         return this._playerStats;
      }
      
      public function get password() : *
      {
         return this._password.real;
      }
      
      public function get nameWithClanTag() : String
      {
         var _loc1_:String = "";
         if(this.playerStats.clanTag != "")
         {
            _loc1_ = this.playerStats.clanTag + " " + this._username.real;
         }
         else
         {
            _loc1_ = this._username.real;
         }
         return _loc1_;
      }
      
      public function destroy() : *
      {
         this._playerStats = null;
         this._password = null;
         this._username = null;
         this._regularUpdateTimer.stop();
         this._regularUpdateTimer.removeEventListener(TimerEvent.TIMER,this.onRegularUpdateTimer);
         this._regularUpdateTimer = null;
         clearInterval(this.unusedAccountInterval);
         clearInterval(this._dailyLimitInterval);
         this.energyClock.removeEventListener(ClockEvent.CHANGE,this.onEnergyClockTick);
         this.energyClock.stopClock();
         this.energyClock.destroy();
         this.energyClock = null;
      }
      
      private function checkServerReponseHash(param1:Event) : Boolean
      {
         var _loc4_:String = null;
         var _loc2_:String = param1.target.data;
         var _loc3_:URLVariables = new URLVariables(_loc2_);
         var _loc5_:Array = _loc2_.split("&");
         _loc5_.pop();
         _loc4_ = _loc5_.join("&");
         if(MD5.hash(_loc4_ + ChazTools.SK) != _loc3_.entirehash)
         {
            return false;
         }
         param1.target.data = _loc3_;
         return true;
      }
   }
}

