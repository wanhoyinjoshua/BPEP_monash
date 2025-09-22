import processing.serial.*;

import processing.serial.*;

Serial myPort;       

//PImage burstGif;

// List all the available serial ports:

// Timer
float timeInRange = 0; // seconds
float lastMillis = 0;
boolean balloonBurst = false;

//leak monitoring 
int leaktime=0;
boolean isLeak= false;
// Leak detection
float leakTime = 0;       // time pressure == 0
int leakCounter = 0;

// Balloon size
float balloonSize = 50;   // initial size
float targetBalloonSize = 50;

float maxBalloonSize = min(displayWidth, displayHeight) * 0.75; // max size

//breathno tracker 
int goodbreaths=0;
int leakedbreaths=0;

//breathing status flag
boolean inspiring = false;
boolean expiring = false;
boolean leaked=false;
boolean crossed_zero=false;
boolean modified=false;
boolean juststarted=true;


void setup() {
  fullScreen();
  
  // List all available serial ports
  println(Serial.list());
  
  // Change 0 to the index of your ESP32 port
  myPort = new Serial(this, Serial.list()[0], 9600);
  
  
  textSize(32);               // Font size for pressure display
  textAlign(RIGHT, TOP);      // Align text to top-right corner
  fill(0);                    // Black text
  //burstGif = loadImage("burst.png"); // place burst.png in Processing "data" folder
}

float pressure = 0;

void draw() {
  background(255);
  float currentMillis = millis();
  float deltaTime = (currentMillis - lastMillis) / 1000.0; // seconds
  lastMillis = currentMillis;

  // Read new data
  while (myPort.available() > 0) {
    String line = myPort.readStringUntil('\n');
    if (line != null) {
      line = line.trim();
      if (line.length() > 0) {
        pressure = float(line); // convert to float
      }
    }
  }
  if(pressure<0 && juststarted==false){
    crossed_zero=true;
    if (leaked){
      modified=true;
    }else{

    modified =false;
    }
    
    //leaked=false;
  }else{
   
  }
  if (!balloonBurst && pressure >= 10 && pressure <= 15) {
    juststarted=false;
    timeInRange += deltaTime;
    leaked=false;
    
    //check if crossing zero and if any leak if no then breath +1 , if not then leaked breath +1 
    if (!balloonBurst && !leaked && !juststarted && crossed_zero==true && modified==false) {
      goodbreaths+=1;
      modified=true;
    }
    else{
      if(modified==false && leaked){
        
     
      }
    }
    // Slowly inflate balloon while in range
    balloonSize += deltaTime * 30;
    balloonSize = constrain(balloonSize, 50, 1000);
  }
  //condition for if pressure =0 for > 0.5s , + counter, decrease baloon size 
  if (!balloonBurst && pressure >= -5 && pressure <= 5) {
    leakTime += deltaTime;
    
    if (leakTime >= 0.5 && juststarted==false) { // leak detected
      
      leaked=true;
      if(modified==false){
        leakedbreaths+=1;
        modified=true;

        
     
      }
      
      
      expiring=false;
      inspiring=false;
      leakCounter++;
      balloonSize -= 50; // deflate balloon
      balloonSize = max(balloonSize, 50); // don't shrink below 50 px
     
    }
  } else {
    leakTime = 0; // reset timer if pressure > 0
  }
  // Map pressure to balloon size
  //float balloonSize = map(pressure, 0, 20, 50, 300); // 0-20 mmHg → 50-300 px
  //balloonSize = constrain(balloonSize, 50, 300);

  // Draw balloon
  
   if (balloonBurst) {
    // Show cartoon burst GIF
    //imageMode(CENTER);
    //image(burstGif, width/2, height/2, min(width, height) * 0.5, min(width, height) * 0.5);
    
    // Show Congratulations text
    textSize(64);
    textAlign(CENTER, CENTER);
    fill(0, 150, 0);
    text("CONGRATULATIONS!", width/2, height * 0.2);
  } else {
    // Draw balloon
    fill(255, 0, 0);
    ellipse(width/2, height/2, balloonSize, balloonSize);
  }
  
  fill(0); // ensure text is visible
  text(round(pressure) + " mmHg", width - 20, 20); // 20 px margin from edges
  textSize(24);
  textAlign(RIGHT, TOP);
  text("Time in range: " + nf(timeInRange, 1, 2) + " s", width - 20, 60);
  text("Leak time: " + nf(leaktime, 1, 2) + " s", width - 20, 100);
  text("Good breaths: " + nf(goodbreaths, 1, 2) + " s", width - 20, 140);
  text("Leaked breaths : " + nf(leakedbreaths, 1, 2) + " s", width - 20, 180);
  
  text("cross zero: " + crossed_zero + " s", width - 20, 220);
  text("leaked: " + leaked + " s", width - 20, 260);
  //text("Leaked breaths : " + nf(leakedbreaths, 1, 2) + " s", width - 20, 300);

  // Check burst condition
  if (timeInRange >= 100 && !balloonBurst) {
    balloonBurst = true;
  }
}
