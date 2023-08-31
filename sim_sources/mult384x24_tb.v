module mult384x24_tb();

   reg clk;
   reg ce;
   reg sclr;
   reg  [383:0] a;
   reg  [23:0]  b;
   reg  [407:0] c;
   wire [407:0] result;
    
    mult384x24  DUT (clk, ce, sclr,   
                     a, b, c,
                     result);
   
   wire [407:0] result_gold;
   assign result_gold = a*b + c;
   
   always #5 clk = ~clk; 
   
   initial begin
    #0 clk = 0; ce=0; sclr=1;
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1;
         a = 384'hFF962FD97EC63D4CED9C4058C31782F21E3C01D65692F22D235664D97AAAA38325161FD16F864FCB6CCD29E427AF6005;
         b = 24'hEFD987; c = 408'h1233411988fe592cae3aa9a793e85b519952d67eb88a9939d83c08de5476c4c95b6d50a76e6a609d104f1f4df1f341c341746;
    #200 a = 384'h14962FD97EC63D4CED9C4058C31782F21E3C01D65692F22D235664D97AAAA38325161FD16F864FCB6CCD29E427AF6005;
         b = 24'h341746; 
         c = 408'h11988fe592cae3aa9a793e85b519952d67eb88a9939d83c08de5476c4c95b6d50a76e6a609d104f1f4df1f341c341746;
    //#10 A = 35'd12; B = 27'd25; C = 48'd27;
    #500 $finish;
   end

endmodule
