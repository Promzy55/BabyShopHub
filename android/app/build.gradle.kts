buildscript {
    dependencies {
     classpath 'com.google.gms:google-services:4.4.0'
 
    }
}

apply plugin: 'com.google.gms.google-services' // Add this at the bottom

dependencies {
  // Add this if not already present
  implementation platform('com.google.firebase:firebase-bom:32.7.0')
  implementation 'com.google.firebase:firebase-auth'
}



