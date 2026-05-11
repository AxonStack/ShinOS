/* first C code that runs after boot assembly*/

//this is the exact function i am calling in my assembly boo.s code
// it xontains up a infinite loop just for a moment so no worries
void kernel_main(void) {
    for(;;){}
}
//after this function the flow is start -> cakk kernel_main -> loop forever (the phase 0th)