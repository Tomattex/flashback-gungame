// Readable reference copy - original obfuscated name: §_-J0§
package
{
   import events.KickButtonEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   
   public class ChatCommands extends Sprite
   {
      
      private var ownerSession:GameSession;
      
      public function ChatCommands(param1:GameSession)
      {
         super();
         this.ownerSession = param1;
      }
      
      public function command(param1:String) : *
      {
         var _loc4_:Number = NaN;
         var _loc5_:* = undefined;
         var _loc6_:int = 0;
         var _loc2_:Array = param1.split(" ");
         var _loc3_:* = 2;
         while(_loc3_ < _loc2_.length)
         {
            _loc2_[1] += " " + _loc2_[_loc3_];
            _loc3_++;
         }
         _loc2_[0] = _loc2_[0].toLowerCase();
         if(_loc2_[0] == "/suicide")
         {
            if(GameSession.localPlayerIndex == 0)
            {
               this.ownerSession.recvSuicide(GameSession.localPlayerIndex);
            }
            else
            {
               GameSession.networkEngine.sendStream.send("recvSuicide",GameSession.localPlayerIndex);
            }
         }
         if(_loc2_[0] == "/ping")
         {
            param1 = "*Your ping is: " + GameSession.players[GameSession.localPlayerIndex].ping + "ms";
            GameSession.bottomBar.addSystemMessage(param1);
         }
         if(_loc2_[0] == "/help")
         {
            param1 = "*Commands are: /suicide /ping /editon username /editoff username /changelevel /favourite /unfavourite /kick username";
            GameSession.bottomBar.addSystemMessage(param1);
         }
         if(_loc2_[0] == "/editon" || _loc2_[0] == "/editoff")
         {
            if(GameSession.localPlayerIndex != 0)
            {
               param1 = "*You do not have permission to use that command";
               GameSession.bottomBar.addSystemMessage(param1);
            }
            else
            {
               _loc4_ = NaN;
               if(_loc2_[1])
               {
                  _loc5_ = 0;
                  while(_loc5_ < GameSession.players.length)
                  {
                     if(GameSession.players[_loc5_])
                     {
                        if(GameSession.players[_loc5_].userName.toLowerCase() == _loc2_[1].toLowerCase() || GameSession.players[_loc5_].userName.toLowerCase() == _loc2_[1].toLowerCase())
                        {
                           _loc4_ = _loc5_;
                           break;
                        }
                     }
                     _loc5_++;
                  }
               }
               else
               {
                  _loc2_[1] = "";
               }
               if(isNaN(_loc4_))
               {
                  param1 = "*Could not find player \'" + _loc2_[1] + "\'";
                  GameSession.bottomBar.addSystemMessage(param1);
               }
               else
               {
                  if(_loc2_[0] == "/editon")
                  {
                     _loc6_ = 1;
                  }
                  else
                  {
                     _loc6_ = 2;
                  }
                  GameSession.players[_loc4_].canEdit = _loc6_;
                  GameSession.networkEngine.sendStream.send("recvUserEditPriviliges",_loc4_,_loc6_);
                  if(_loc6_ == 1)
                  {
                     param1 = "*" + GameSession.players[_loc4_].userName + " now has special editing privileges!";
                  }
                  else if(_loc6_ == 2)
                  {
                     param1 = "*" + GameSession.players[_loc4_].userName + " can no longer edit!";
                  }
                  GameSession.bottomBar.addSystemMessage(param1);
               }
            }
         }
         if(_loc2_[0] == "/changelevel")
         {
            if(GameSession.localPlayerIndex != 0)
            {
               param1 = "*You do not have permission to use that command";
               GameSession.bottomBar.addSystemMessage(param1);
            }
            else
            {
               dispatchEvent(new Event("openVault"));
            }
         }
         if(_loc2_[0] == "/favourite" || _loc2_[0] == "/favorite")
         {
            if(!GunGameMain.localPlayerAccount.loggedIn)
            {
               param1 = "*You must be logged in to favourite a map!";
               GameSession.bottomBar.addSystemMessage(param1);
            }
            else if(GameSession.world.levelData.rawLevelData.id == 0)
            {
               param1 = "*This level can\'t be favourited because it\'s not yet been saved!";
               GameSession.bottomBar.addSystemMessage(param1);
            }
            else
            {
               this.favouriteLevel(GameSession.world.levelData.rawLevelData.id);
               param1 = "*Level added to your favourites!";
               GameSession.bottomBar.addSystemMessage(param1);
            }
         }
         if(_loc2_[0] == "/unfavourite" || _loc2_[0] == "/unfavorite")
         {
            if(!GunGameMain.localPlayerAccount.loggedIn)
            {
               param1 = "*You must be logged in to unfavourite a map!";
               GameSession.bottomBar.addSystemMessage(param1);
            }
            else if(GameSession.world.levelData.rawLevelData.id == 0)
            {
               param1 = "*This level can\'t be unfavourited because it\'s not yet been saved!";
               GameSession.bottomBar.addSystemMessage(param1);
            }
            else
            {
               this.unfavouriteLevel(GameSession.world.levelData.rawLevelData.id);
               param1 = "*Level removed from favourites!";
               GameSession.bottomBar.addSystemMessage(param1);
            }
         }
         if(_loc2_[0] == "/blockrespawntime")
         {
            if(GameSession.localPlayerIndex == 0)
            {
               if(Number(_loc2_[1]) > 0)
               {
                  GameSession.world.blockRespawnTime = Number(_loc2_[1]);
                  GameSession.networkEngine.sendStream.send("recvTerrainDamageToggle",GameSession.world.terrainDamageEnabled,GameSession.world.blockRespawnTime);
                  param1 = "*Block respawn time set to " + _loc2_[1] + "ms";
                  GameSession.bottomBar.addSystemMessage(param1);
               }
               else
               {
                  param1 = "*Unable to set block respawn time";
                  GameSession.bottomBar.addSystemMessage(param1);
               }
            }
         }
         if(_loc2_[0] == "/blockdamagemultiplier")
         {
            if(GameSession.localPlayerIndex == 0)
            {
               if(Number(_loc2_[1]) >= 0)
               {
                  GameSession.world.blockDamageMultiplier = Number(_loc2_[1]);
                  GameSession.networkEngine.sendStream.send("recvTerrainDamageToggle",GameSession.world.terrainDamageEnabled,-1,GameSession.world.blockDamageMultiplier);
                  param1 = "*Block damage multiplier set to " + _loc2_[1];
                  GameSession.bottomBar.addSystemMessage(param1);
               }
               else
               {
                  param1 = "*Unable to set block damage multiplier";
                  GameSession.bottomBar.addSystemMessage(param1);
               }
            }
         }
         if(_loc2_[0] == "/kick")
         {
            if(GameSession.localPlayerIndex == 0)
            {
               _loc4_ = NaN;
               if(_loc2_[1])
               {
                  _loc5_ = 0;
                  while(_loc5_ < GameSession.players.length)
                  {
                     if(GameSession.players[_loc5_])
                     {
                        if(GameSession.players[_loc5_].userName.toLowerCase() == _loc2_[1].toLowerCase() || GameSession.players[_loc5_].userName.toLowerCase() == _loc2_[1].toLowerCase())
                        {
                           _loc4_ = _loc5_;
                           break;
                        }
                     }
                     _loc5_++;
                  }
               }
               else
               {
                  _loc2_[1] = "";
               }
               if(isNaN(_loc4_))
               {
                  param1 = "*Could not find player \'" + _loc2_[1] + "\'";
                  GameSession.bottomBar.addSystemMessage(param1);
               }
               else if(_loc4_ == 0)
               {
                  param1 = "*You can\'t kick yourself";
                  GameSession.bottomBar.addSystemMessage(param1);
               }
               else
               {
                  dispatchEvent(new KickButtonEvent(KickButtonEvent.KICK_CLICKED,_loc4_));
                  param1 = "*Kicking " + _loc2_[1];
                  GameSession.bottomBar.addSystemMessage(param1);
               }
            }
            else
            {
               param1 = "*You do not have permission to use that command";
               GameSession.bottomBar.addSystemMessage(param1);
            }
         }
      }
      
      public function favouriteLevel(param1:Number) : *
      {
         var completed:Function = null;
         var mapID:Number = param1;
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
         };
         var loader:URLLoader = new URLLoader();
         var urlreq:URLRequest = new URLRequest("http://www.multiplayer.gg/gungame/scripts/maps3.php");
         var urlvars:URLVariables = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.POST;
         urlvars.task = 4;
         urlvars.anticache = String(Math.random() * 100000);
         urlvars.mapid = mapID;
         urlvars.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         urlvars.password = GunGameMain.localPlayerAccount.password;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
      }
      
      public function unfavouriteLevel(param1:Number) : *
      {
         var completed:Function = null;
         var mapID:Number = param1;
         completed = function(param1:Event):void
         {
            var _loc2_:URLLoader = URLLoader(param1.target);
         };
         var loader:URLLoader = new URLLoader();
         var urlreq:URLRequest = new URLRequest("http://www.multiplayer.gg/gungame/scripts/maps3.php");
         var urlvars:URLVariables = new URLVariables();
         loader.dataFormat = URLLoaderDataFormat.VARIABLES;
         urlreq.method = URLRequestMethod.POST;
         urlvars.task = 5;
         urlvars.anticache = String(Math.random() * 100000);
         urlvars.mapid = mapID;
         urlvars.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         urlvars.password = GunGameMain.localPlayerAccount.password;
         urlreq.data = urlvars;
         loader.addEventListener(Event.COMPLETE,completed);
         loader.load(urlreq);
      }
      
      public function destroy() : *
      {
         this.ownerSession = null;
      }
   }
}

