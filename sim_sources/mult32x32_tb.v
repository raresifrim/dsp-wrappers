module mult32x32_tb();

    reg clk, ce, sclr;
    
    reg [31:0] A;
    reg [31:0] B;
    wire [63:0] P;
    
    mult32x32 DUT (clk, ce, sclr,   
                   A, B,
                   P);
   
    reg [63:0] result_gold;
   
    always #5 clk = ~clk; 
            
   initial begin
    #0 clk = 0; ce=0; sclr=1;
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1; A = 32'h1234_1746; B = 32'hBAF7_6005;
    result_gold = A*B;
    #10 A = 32'h3417_46AB; B = 32'hAF60_5746;
    result_gold = A*B;
    #10 A = 32'h41c3_4174; B = 32'h9E42_71f3;
    result_gold = A*B;
    #100 $finish;
   end

endmodule
