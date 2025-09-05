/*
   Justin Greenberg
   08/22/24
   
   --- Composition or Noise? ---
   
   Program written in ChucK initially used to computer-generate chord progressions in the classical style.
   After using ChucK's features to play around with the sound generated, I shifted my intentions toward this project.
*/

SqrOsc osc => ADSR env => dac;
SqrOsc osc2 => env => dac;
SqrOsc osc3 => env => dac;
SqrOsc osc4 => env => dac;

env.set(40::ms, 20::ms, 0.6, 50::ms);


0.05 => osc.gain;
0.05 => osc2.gain;
0.05 => osc3.gain;
0.05 => osc4.gain;
/*
0 - C
1 - C# Db
2 - D
3 - D# Eb
4 - E
5 - F
6 - F# Gb
7 - G
8 - G# Ab
9 - A
10 - A# Bb
11 - B
*/

// Arrays for each possible chord
[0,4,7] @=> int I[];
[0,5,7] @=> int Isus4[];
[2,5,9] @=> int ii[];
[2,5,9,0] @=> int ii7[];
[2,6,9,0] @=> int V7ofV[];
[5,8,0] @=> int iv[];
[5,9,0] @=> int IV[];
[7,11,2] @=> int V[];
[7,11,2,0] @=> int V7[];
[9,0,4] @=> int vi[];
[-1,2,5] @=> int viio[];

// Set the octave of each oscillator
36  => int offset;
60 => int offset2;
72 => int offset3;
84 => int offset4;

// Std.mtof is Midi Note numbers. 
// 0 is C-2, 12 is C-1, 24 is C0, 36 is C1, 48 is C2, etc

// Set intial chord to be a I chord
I @=> int currentChord[];
1 => int numOfChords;
400 @=> float length;

// Loop playback until the length of each note is very small
while(length > 0.00001)
{
    printChordName(currentChord);
    playChord(currentChord,4,length::ms);
    0.95 * length => length;
    getNextChord(currentChord) @=> currentChord;
}

// Function to output the chord inputed based on length and the number of notes/beats
fun void playChord(int chord[], int notesPerChord, dur beatLength)
{
    
    Std.mtof(chord[0] + offset) => osc.freq;
    Std.mtof(chord[1] + offset2) => osc2.freq;
    Std.mtof(chord[2] + offset3) => osc3.freq;
    Std.mtof(chord[0] + offset4) => osc4.freq;
    
    env.keyOn();
    beatLength => now;
    env.keyOff();
    for(0 => int i; i < notesPerChord - 1; i++)
    {
        if(chord.size() == 3)
        {
            Std.mtof(chord[Math.random2(0,2)] + offset2) => osc2.freq;
            Std.mtof(chord[Math.random2(0,2)] + offset3) => osc3.freq;
            Std.mtof(chord[Math.random2(0,2)] + offset4) => osc4.freq;
        }
        else
        {
            Std.mtof(chord[Math.random2(0,3)] + offset2) => osc2.freq;
            Std.mtof(chord[Math.random2(0,2)] + offset3) => osc3.freq;
            Std.mtof(chord[Math.random2(0,2)] + offset4) => osc4.freq;
        }
        env.keyOn();
        beatLength => now;
        env.keyOff();
    }
}

// Return the next chord by calling each of the individual functions
fun int[] getNextChord(int curChord[])
{
    if(curChord == I)
    {
        return getChordAfterI();
    }
    else if(curChord == Isus4) {
        return I;
    }
    else if(curChord == ii || curChord == ii7) {
        return getChordAfterii();
    }
    else if(curChord == V7ofV) {
        return getChordAfterV7ofV();
    }
    else if(curChord == iv) {
        return getChordAfteriv();
    }
    else if(curChord == IV) {
        return getChordAfterIV();
    }
    else if(curChord == V || curChord == V7) {
        return getChordAfterV();
    }
    else if(curChord == vi) {
        return getChordAftervi();
    }
    else {
        return getChordAfterviio();
    }
}

fun int[] getChordAfterI()
{
    // Return the array of the Midi numbers for the chord after I chord
    // Use a weighted average to determine the chord
    /*
     15 - V
     15 - V7
     15 - IV
     10 - ii
     15 - ii7
     10 - vi
     10 - I
     10 - viio
    */
    
    Math.random2(0, 99) => int num;
    if(num < 15) {
        return V;
    }
    else if(num < 30) {
        return V7;
    }
    else if(num < 45) {
        return IV;
    }
    else if(num < 55) {
        return ii;
    }
    else if(num < 70) {
        return ii7;
    }
    else if(num < 80) {
        return vi;
    }
    else if(num < 90) {
        return I;
    }
    else {
        return viio;
    }
}

fun int[] getChordAfterii()
{
    // Return the array of the Midi numbers for the chord after ii or ii7 chord
    // Use a weighted average to determine the chord
    /*
    50 - V7
    30 - V
    10 - vi
    10 - I
    */
    
    Math.random2(0,99) => int num;
    if(num < 50) {
        return V7;
    }
    else if(num < 80) {
        return V;
    }
    else if(num < 90) {
        return vi;
    }
    else {
        return I;
    }
}


fun int[] getChordAfterV7ofV()
{
    // Return the array of the Midi numbers for the chord after V7/V chord
    // Use a weighted average to determine the chord
    /*
    70 - V7
    30 - V
    */
    
    Math.random2(0,99) => int num;
    if(num < 70) {
        return V7;
    }
    else {
        return V;
    }
}

fun int[] getChordAfteriv()
{
    // Return the array of the Midi numbers for the chord after iv chord
    // Use a weighted average to determine the chord
    /*
    50 - I
    30 - Isus4
    20 - vi
    */
    
    Math.random2(0,99) => int num;
    if(num < 50) {
        return I;
    }
    else if(num < 80) {
        return Isus4;
    }
    else {
        return vi;
    }
}

fun int[] getChordAfterIV()
{
    // Return the array of the Midi numbers for the chord after IV chord
    // Use a weighted average to determine the chord
    /*
    30 - V7
    10 - V
    20 - iv
    20 - I
    10 - vi
    5 - ii
    5 - ii7
    */
    
    Math.random2(0,99) => int num;
    if(num < 30) {
        return V7;
    }
    else if(num < 40) {
        return V;
    }
    else if(num < 60) {
        return iv;
    }
    else if(num < 80) {
        return I;
    }
    else if(num < 90) {
        return vi;
    }
    else if(num < 95) {
        return ii;
    }
    else {
        return ii7;
    }
}

fun int[] getChordAfterV()
{
    // Return the array of the Midi numbers for the chord after V or V7 chord
    // Use a weighted average to determine the chord
    /*
     65 - I
     35 - vi
    */
    
    Math.random2(0,99) => int num;
    if(num < 65) {
        return I;
    }
    else {
        return vi;
    }
}

fun int[] getChordAftervi()
{
    // Return the array of the Midi numbers for the chord after vi chord
    // Use a weighted average to determine the chord
    /*
    15 - ii
    15 - ii7
    20 - V7ofV
    10 - I
    20 - V
    10 - V7
    10 - IV
    */
    
    Math.random2(0,99) => int num;
    if(num < 15) {
        return ii;
    }
    else if(num < 30) {
        return ii7;
    }
    else if(num < 50) {
        return V7ofV;
    }
    else if(num < 60) {
        return I;
    }
    else if(num < 80) {
        return V;
    }
    else if(num < 90) {
        return V7;
    }
    else {
        return IV;
    }
}

fun int[] getChordAfterviio()
{
    // Return the array of the Midi numbers for the chord after viio chord
    // Use a weighted average to determine the chord
    /*
    90 - I
    10 - V7
    */
    
    Math.random2(0,99) => int num;
    if(num < 90)
    {
        return I;
    }
    else
    {
        return V7;
    }
}

// Print to the virtual machine the name of the current chord for testing
fun void printChordName(int chord[])
{
    if(chord == I) {
        <<<"I">>>;
    }
    else if(chord == Isus4) {
        <<<"Isus4">>>;
    }
    else if(chord == ii) {
        <<<"ii">>>;
    }
    else if(chord == ii7) {
        <<<"ii7">>>;
    }
    else if(chord == V7ofV) {
        <<<"V7/V">>>;
    }
    else if(chord == iv) {
        <<<"iv">>>;
    }
    else if(chord == IV) {
        <<<"IV">>>;
    }
    else if(chord == V) {
        <<<"V">>>;
    }
    else if(chord == V7) {
        <<<"V7">>>;
    }
    else if(chord == vi) {
        <<<"vi">>>;
    }
    else if(chord == viio) {
        <<<"viio">>>;
    }
}