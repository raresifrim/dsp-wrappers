module mult64x64_tb();

    reg clk, ce, sclr;
    
    reg [63:0] A;
    reg [63:0] B;
    wire [127:0] P;
    
    mult64x64 DUT (clk, ce, sclr,   
                   A, B,
                   P);
                 
   
    reg [127:0] result_gold;
   
   always #5 clk = ~clk; 
    
   initial begin
    #0 clk = 1; ce=0; sclr=1; A = 64'h1234_1746_1234_1746; B = 64'hBAF7_6005_BAF7_6005;
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1;
    result_gold = A*B;
    #10 A = 64'h1234_5678_3417_46AB; B = 64'hABCD_9876_AF60_5746;
    result_gold = A*B;
    #10 A = 64'hAC3F_BD4E_41c3_4174; B = 64'h87EA_AC64_9E42_71f3;
    result_gold = A*B;
    #200 $finish;
   end

endmodule
