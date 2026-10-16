import ASCIIs.py

#####################################
#   ____ _                          #
#  / ___| | __ _ ___ ___  ___  ___  #
# | |   | |/ _` / __/ __|/ _ \/ __| #
# | |___| | (_| \__ \__ \  __/\__ \ #
#  \____|_|\__,_|___/___/\___||___/ #
#                                   #
#####################################

class Bot:
        def __init__(self, name, path, aiLevel):
                self.name = name                
                self.setPath = setPath
                self.aiLevel = aiLevel
                self.isQueuedToMove=False
                self.failNextMove=False
                
        def reset(self):
                self.failNextMove = True
                self.pathIndex = 0
        
        def move(self):
                self.pathIndex

        
bots
