`timescale 1ns / 1ps

module madd24_tb();

    reg clk, ce, sclr;
    
    reg [23:0] A;
    reg [23:0] B;
    reg [23:0] C;
    wire [47:0] P;
    
    madd24 DUT (clk, ce, sclr,   
                A, B, C,
                P);
   
    reg [47:0] result_gold;
   
   always #5 clk = ~clk; 
            
   initial begin
    #0 clk = 0; ce=0; sclr=1;
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1; A = 24'h341746; B = 24'hAF6005; C = 24'h0;
    result_gold = A*B + C;
    #10 A = 24'h341746; B = 24'hAF6005; C = 24'h341746;
    result_gold = A*B + C;
    #10 A = 24'h341746; B = 24'h29E427; C = 24'h1f341c;
    result_gold = A*B + C;
    #100 $finish;
   end

endmodule
