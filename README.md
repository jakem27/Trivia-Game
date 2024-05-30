# Trivia App
## Getting Started
This project is written in Dart and Flutter, which will need to be installed to run the project (Dart: >=3.3.0 <4.0.0, Flutter: >=3.19.2
).

To run, clone/download this repository. Then in the terminal, navigate to the project directory (`cd project_directory_name_here`) and execute the following:
```
flutter pub get
flutter run
```
Finally, select your device when prompted, and run the app!
## Project Structure


Retrieving data from the API - api_lookups, question_retriever, question_provider, loading_screen

Drawing Profile Picture - draw_area_state, drawing, profile_picture, tools, drawing_provider, draw_area, drawing_painter, profile_page

Menu Navigation - main_screen, categories, score_page

Game Play - streak_game, timed_game

## Data Design
### Data Structure: `QuizQuestion` (& related enums)
Each trivia question, which we save into a class called QuizQuestion, saves all of the information about that question which is given to us by the API. This includes the question category, difficulty, and type (multiple choice vs boolean), which we chose to store as enums (QuestionCategory, QuestionDifficulty, and QuestionType respectively), since there are a fixed number of possibilities for each of these attributes predefined by the API. Also note we added .unknown options to each enum to account for any malformed data received from the API. Along with the category, difficulty, and type, we store the question itself as a String, as well as the correct answer (also String) and a short list of Strings containing both incorrect answer options (provided by the API) and the correct answer.

## Data Flow
### Provider & API Helper: `QuestionProvider` & `QuestionRetriever`
Our QuestionProvider is used in conjunction with QuestionRetriever to store a list of trivia questions (parsed into our QuizQuestion class) fetched from the Open Trivia Database API.

Every time the fetchAndUpdateQuestions() method from our QuestionRetriever class is called, we call our QuestionProvider's updateQuestions method with the new list of questions retrieved from the API as its parameter, which will update the provider to contain this new list of questions (along with notifying listeners).

On a failed query to the API, the fetchAndUpdateQuestions() will attempt to requery if given a rate limit error, but if not, it will return an exception and update the provider to contain an empty question list. We purposefully chose to throw an exception in this case as the FutureBuilder we use in the loading screen can handle this error and relay a message about the error to the user without crashing the app.

In our design, our LoadingScreen is calling the fetchAndUpdateQuestions method, which populates our QuestionProvider with QuizQuestions for our StreakGame or TimedGame to access.

### Provider: `ScoreProvider`

Our ScoreProvider class stores the user’s high score for both the Streak and Timed game modes. The high score values are updated whenever their respective game modes end (note they aren’t updated if a user clicks the home button in the middle of a game). The main/home screen gets these high scores from the provider and displays them.

### Provider: `DrawingProvider`
This was a provider very similar to the one used in DrawingApp. Our DrawingProvider keeps track of the current Tool and Color selected on our drawing screen, as well as the current Drawing and pending DrawAction and commands used in our canvas for drawing the profile picture. To implement undo/redo functionality, it also keeps track of a list of past and future DrawActions.
### Provider: `ProfilePicProvider`
This Provider keeps track of the user's current profile picture as an UInt8List variable type (basically stores the image the user draws as bytes) and converts this back to an image on MainScreen when the user presses the Save button in the ProfilePage screen. By default, the profile picture is a Sample image present in the assets folder under lib.