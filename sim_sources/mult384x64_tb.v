module mult384x64_tb();

   reg clk;
   reg ce;
   reg sclr;
   reg  [383:0] a;
   reg  [63:0]  b;
   reg  [447:0] c;
   wire [447:0] result;
    
    mult384x64  DUT (clk, ce, sclr,   
                     a, b, c,
                     result);
   
   wire [447:0] result_gold;
   assign result_gold = a*b + c;
   
   always #5 clk = ~clk; 
   
   initial begin
    #0 clk = 0; ce=0; sclr=1;
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1;
         a = 384'hFF962FD97EC63D4CED9C4058C31782F21E3C01D65692F22D235664D97AAAA38325161FD16F864FCB6CCD29E427AF6005;
         b = 64'hABEF_D987_1234_1746; 
         c = 448'hAABD70123BC1233411988fe592cae3aa9a793e85b519952d67eb88a9939d83c08de5476c4c95b6d50a76e6a609d104f1f4df1f341c341746;
    #300 a = 384'h14962FD97EC63D4CED9C4058C31782F21E3C01D65692F22D235664D97AAAA38325161FD16F864FCB6CCD29E427AF6005;
         b = 64'h1234_1746_ABEF_D987; 
         c = 448'hAABD70123BC1233411988fe592cae3aa9a793e85b519952d67eb88a9939d83c08de5476c4c95b6d50a76e6a609d104f1f4df1f341c341746;
    #300 $finish;
   end

endmodule
