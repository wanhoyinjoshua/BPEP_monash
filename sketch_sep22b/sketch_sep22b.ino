

#include <Wire.h>
#include <Adafruit_BMP085.h>

Adafruit_BMP085 bmp;

int oldpressure=0;
int newpressure;
int diff;

const unsigned long CALIBRATION_TIME = 10000; // 10 seconds in ms

// Calibration data
float baselineAverage = 0;
float baselineStdDev = 0;
float baselineMin = 0;
float baselineMax = 0;

const int MAX_SAMPLES = 200; // Limit samples to avoid memory overflow
const int HA2HG =0.00750062;
float readings[MAX_SAMPLES];
int sampleCount = 0;
bool calibrationDone = false;
unsigned long startTime = 0;

void setup() {
  Serial.begin(9600);
  if (!bmp.begin()) {
	Serial.println("Could not find a valid BMP085/BMP180 sensor, check wiring!");
	while (1) {}
  }
}
  
void loop() {

  unsigned long currentTime = millis();


  if (!calibrationDone) {
    if (currentTime - startTime <= CALIBRATION_TIME) {
      // Collect readings during first 10 seconds
      if (sampleCount < MAX_SAMPLES) {
        float pressure = bmp.readPressure();
        readings[sampleCount] = pressure;
        sampleCount++;

        Serial.print("Collecting sample #");
        Serial.print(sampleCount);
        Serial.print(": ");
        Serial.println(pressure);
      }
      delay(100); // sample every 100ms
    } else {
      // After 10 seconds, calculate baseline
      calculateBaseline();
      calibrationDone = true;

      Serial.println("Baseline calibration complete!");
      Serial.print("Average: "); Serial.println(baselineAverage);
      Serial.print("Std Dev: "); Serial.println(baselineStdDev);
      Serial.print("Min: "); Serial.println(baselineMin);
      Serial.print("Max: "); Serial.println(baselineMax);
    }
  }
  float processingvalue=0;
  newpressure= bmp.readPressure();
   if (abs(newpressure - baselineAverage) > (4 * baselineStdDev)) {
    processingvalue=(newpressure-baselineAverage)* 0.00750062;
   
    }
  else{
    processingvalue=0;
    

  }

  Serial.println(processingvalue);
  //Serial.print("Temperature = ");
  //Serial.print(bmp.readTemperature());
  //Serial.println(" *C");
    
  //Serial.print("Pressure = ");
  //Serial.print(bmp.readPressure());
  //Serial.println(" Pa");
    
  // Calculate altitude assuming 'standard' barometric
  // pressure of 1013.25 millibar = 101325 Pascal

  //Serial.print("Altitude = ");
  //Serial.print(bmp.readAltitude());
  //Serial.println(" meters");

  //Serial.print("Pressure at sealevel (calculated) = ");
  //Serial.print(bmp.readSealevelPressure());
  //Serial.println(" Pa");

  // you can get a more precise measurement of altitude
  // if you know the current sea level pressure which will
  // vary with weather and such. If it is 1015 millibars
  // that is equal to 101500 Pascals.
  //Serial.print("Real altitude = ");
  //Serial.print(bmp.readAltitude(102000));
  //Serial.println(" meters");
    
  //Serial.println();
  oldpressure = bmp.readPressure();
  delay(100);
}



void calculateBaseline() {
  // Calculate average
  float sum = 0;
  baselineMin = readings[0];
  baselineMax = readings[0];

  for (int i = 0; i < sampleCount; i++) {
    float value = readings[i];
    sum += value;

    if (value < baselineMin) baselineMin = value;
    if (value > baselineMax) baselineMax = value;
  }

  baselineAverage = sum / sampleCount;

  // Calculate standard deviation
  float variance = 0;
  for (int i = 0; i < sampleCount; i++) {
    variance += pow(readings[i] - baselineAverage, 2);
  }
  variance /= sampleCount;
  baselineStdDev = sqrt(variance);
}
