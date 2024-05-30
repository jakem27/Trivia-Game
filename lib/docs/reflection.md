## Topics applied:

## Properties of People: Vision
-  While considering properties of vision, we focused on the principles of color perception, visual hierarchy, and legibility. 
- In regards to color, our answer buttons turn green when a correct answer is selected and red when an incorrect answer is selected by the player, which ties into the natural associations with these colors and provides instant feedback to players
- We also used a high-contrast background for text elements, which has light colored-text on a dark background so players can easily read the text
- We introduced a clear visual hierarchy. Since people tend to read from top-to-bottom, our questions are present in a larger font at the top, and the answer choices are at the bottom. 

## Properties of People: Motor Control (e.g. Fitts’s Law)
- We paid attention to Fitts’s Law by making sure that our answer buttons are large and appropriately spaced, making them easy targets for the players to select while they are in game mode. 


## Stateless & stateful widgets
- We make use of both stateful and stateless widgets in our design. For example, both of our game views (TimedGame and StreakGame) are stateful widgets, keeping track of things like the player’s current score, while our end screen view (ScorePage) is a stateless widget with only a final field for the player’s score which is passed in via the constructor.
   - DrawAreaState is also a Stateful Widget primarily because it's going to change every time a user draws something and also because we need to keep a track of the user's current profile picture.
   - Similarly, MainScreen is also a Stateful Widget as the profile pic being displayed can change.


## Querying web services
Our project makes use of the Open Trivia Database API (https://opentdb.com/). Through our QuestionRetriever class, we specify the difficulty, category, and type (multiple choice vs true/false) of questions we will be querying the API/database for, as well as how many questions to get. 
Drawing with Canvas, e.g. for custom UI widgets/components
Our app allows the user to paint a custom profile picture
Undo and Redo
Like in the Drawing App assignment, our drawing canvas allows the user to undo and redo painting actions to create a profile picture 

## Changes from our original plan:
- Instead of having an intermediate profile screen between the home screen and the drawing canvas (that would be accessible by clicking the profile picture), we combined the profile page with the home page. Our original design for the home page was to just have the game mode buttons and a small profile picture, but we felt we could better utilize the home screen space by displaying the user’s profile picture and high scores as well.

- We had originally planned to implement a 3rd game mode “Battle,” which would be some form of local multiplayer trivia game. If we were to continue to work on the app, this may be something we would implement, but we felt with the requirements and time constraints of this project this game mode was not necessary to include in a Minimum Viable Product (MVP).

- In our original design of our game options/settings page, we had planned to allow users to select both the difficulty and type of questions in addition to the category. We ultimately decided to focus on multiple choice questions and omit the difficulty options since difficulty is pretty subjective (especially with the questions from the API which seemed to range greatly in difficulty within the same difficulty category)



## How our understanding of topics were challenged/deepened:
- In previous projects, we didn’t actually write the code that interacted with online services (e.g., the weather API). Implementing our QuestionRetriever challenged us to familiarize ourselves with the Open Trivia Database API and implement asynchronous IO concepts into our application in order to properly query this database.
   - Accessing outside services and using asynchronously/Futures provides more opportunities for unexpected error or robustness issues. Our QuestionRetriever + loading screen (which calls the methods to fetch the questions) had to make sure to not crash on any API failures, and to communicate any errors to the user.
   - With the trivia database’s API specifically, there is also the possibility of a rate limit error when we try to run queries within 5 seconds of each other (although we could keep requerying with no reset to this time limit - basically we are limited to one successful question query every 5 seconds). To provide a better user experience, we chose to handle any rate limit errors (communicated via a response code form the API) by waiting and requerying the API instead of throwing an error immediately. Paired with our loading screen which waits for the question fetching method to complete, this allows users to see a loading page with a loading icon instead of an error page which would force users to go back to a previous screen.

Working with an app that has a number of different screens/views emphasizes the importance of good data design. Planning before coding which widgets will be stateful, what state they will store locally, and what state they will get and/or set in a provider is crucial for maintaining an organized project where each view can access the data it needs.

Because we had so many different views in this project, we had to make use of different Navigator functions. In previous projects, we usually just had one screen to push on then pop off the Navigator, however in our Trivia app there can be up to 3 or 4 views on the Navigator stack at a time, forcing us to be very thoughtful about how we handle navigation. For example, in order to get back to the home screen without pressing a back button for each view on the stack, we used Navigator’s popUntil function with the predicate !Navigator.canPop

## Areas for future work:
-  In our original design of the app, we had planned for 3rd game mode which would be some sort of local multiplayer trivia battle. If we were to continue working on this app, adding more game modes such as this would likely be our next step. In our brainstorming process, we also thought about implementing online multiplayer game modes, but to be honest none of us know how that would work. Given more time to research into how concurrent multiplayer games could be done well in Flutter, multiplayer game modes would definitely be a next step.
- As we were working through implementing the profile picture drawing canvas, we had originally been saving the user’s drawing as a file and loading it whenever they were on the home screen. In doing so, we had unintentionally made the image persist between reloads, but we were unable to get this functioning outside of Android devices for whatever reason so we decided to pivot to another approach which didn’t involve this data persistence. Given more time, having profile data (including both the profile pic and high scores) persist between reloads - possibly by using Hive like in Journal Pt. 2 - would be something to focus on.
- One potential future update that would help new users become familiar with our app would be to provide a walkthrough tutorial that guides the user through different aspects of the app. In its current state that app isn’t that complex, but if we were to add more game modes or features a walkthrough could help new users.
- In terms of accessibility, we could make some adjustments to the use of color throughout the app. For example, when a right or wrong answer is selected in game mode, the answer button turns either red or green, which might not be accessible for players with some form of red-green colorblindness. 

## CSE 340 as a whole:
- The most valuable thing we learned in CSE340 that will help us beyond class is:
 - The most valuable thing I learned in CSE 340 was the art of hunting for a solution. There were a lot of situations where I was stuck and had absolutely no idea of how to fix a bug, and this is where resources like StackOverflow, Flutter Docs, GeeksforGeeks, and sometimes, ChatGPT came in clutch. This skill will be of paramount importance even in the future, when I'm working on projects in the industry or am learning a whole new framework like React Native. While learning something so vast as App development, one is bound to come across big hurdles, especially when they start out. 

- Some advice we would give ourselves at the start of the quarter:
 - One piece of advice I would have given myself at the start of the quarter - or really to anyone taking this class - is to really try and keep up on assignments and not rely on resubmissions. Resubs are super useful in that you get the opportunity to address specific feedback on areas where you lost points, but with the steady flow of assignments and peer audits to do in this class, having to also juggle revisions of a previous assignment can be hard to handle, especially if the first version of the assignment you submitted was far from complete. 
   - My advice to future students of this course is to not be afraid of asking questions. Throughout this course, I was extremely active in the EdBoard, making private posts for my issues and they helped me a lot!!
Another piece of advice would be to become more familiar with Git

## Resources Used:
Flutter and Dart official documentation
https://stackoverflow.com/questions/56201074/how-to-encode-and-decode-base64-and-base64url-in-flutter-dart : tips on how to combine base64 and utf8 decoders
https://stackoverflow.com/questions/51983011/when-should-i-use-a-futurebuilder : Tips on how to use FutureBuilder for the loading screen
https://stackoverflow.com/questions/51338041/how-to-save-image-file-in-flutter-file-selected-using-image-picker-plugin : Advice on saving images for profile picture

