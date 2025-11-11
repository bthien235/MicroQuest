# microquest
Hệ thống học tập vi mô (microlearning) kết hợp trò chơi hóa (gamification)
Cau truc thu muc :

{
  "users": {
    "{userId}": {
      "displayName": "string",
      "email": "string",
      "photoURL": "string",
      "totalXP": "number",
      "level": "number",
      "currentStreak": "number",
      "longestStreak": "number",
      "lastActiveDate": "timestamp",
      "createdAt": "timestamp",
      "achievements": {
        "{achievementId}": "timestamp"
      }
    }
  },
  
  "lessons": {
    "{lessonId}": {
      "title": "string",
      "description": "string",
      "creatorId": "string",
      "category": "string",
      "isPublic": "boolean",
      "createdAt": "timestamp",
      "updatedAt": "timestamp",
      "totalCards": "number",
      "studyCount": "number",
      "tags": ["string"]
    }
  },
  
  "lessons/{lessonId}/cards": {
    "{cardId}": {
      "front": "string",
      "back": "string",
      "imageURL": "string",
      "order": "number",
      "difficulty": "string"
    }
  },
  
  "userProgress": {
    "{userId}": {
      "lessons": {
        "{lessonId}": {
          "lessonId": "string",
          "completedCards": "number",
          "totalCards": "number",
          "lastStudied": "timestamp",
          "masteryLevel": "number",
          "xpEarned": "number"
        }
      },
      "cardStats": {
        "{cardId}": {
          "cardId": "string",
          "lessonId": "string",
          "correctCount": "number",
          "incorrectCount": "number",
          "lastReviewed": "timestamp",
          "nextReviewDate": "timestamp",
          "easeFactor": "number"
        }
      }
    }
  },
  
  "leaderboards": {
    "{leagueId}": {
      "leagueName": "string",
      "weekStartDate": "timestamp",
      "weekEndDate": "timestamp",
      "status": "string",
      "participants": {
        "{userId}": {
          "userId": "string",
          "displayName": "string",
          "photoURL": "string",
          "weeklyXP": "number",
          "rank": "number",
          "isPromoted": "boolean",
          "isDemoted": "boolean"
        }
      }
    }
  },
  
  "globalLeaderboard": {
    "{userId}": {
      "displayName": "string",
      "photoURL": "string",
      "totalXP": "number",
      "level": "number",
      "lastUpdated": "timestamp"
    }
  },
  
  "friendships": {
    "{userId}": {
      "friends": {
        "{friendId}": {
          "friendId": "string",
          "displayName": "string",
          "photoURL": "string",
          "totalXP": "number",
          "addedAt": "timestamp"
        }
      }
    }
  },
  
  "friendLeaderboard": {
    "{userId}": {
      "rankings": {
        "{friendId}": {
          "friendId": "string",
          "displayName": "string",
          "weeklyXP": "number",
          "totalXP": "number",
          "rank": "number"
        }
      }
    }
  },
  
  "activities": {
    "{activityId}": {
      "userId": "string",
      "type": "string",
      "xpGained": "number",
      "timestamp": "timestamp",
      "metadata": {
        "{key}": "any"
      }
    }
  },
  
  "achievements": {
    "{achievementId}": {
      "title": "string",
      "description": "string",
      "icon": "string",
      "requiredCount": "number",
      "xpReward": "number",
      "category": "string"
    }
  },
  
  "dailyChallenges": {
    "{date}": {
      "challengeType": "string",
      "description": "string",
      "xpReward": "number",
      "targetCount": "number",
      "startDate": "timestamp",
      "endDate": "timestamp"
    }
  },
  
  "userChallenges": {
    "{userId}": {
      "challenges": {
        "{challengeId}": {
          "challengeId": "string",
          "progress": "number",
          "completed": "boolean",
          "completedAt": "timestamp | null"
        }
      }
    }
  }
}

=======
