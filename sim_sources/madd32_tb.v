module madd32_tb();

    reg clk, ce, sclr;
    
    reg [31:0] A;
    reg [31:0] B;
    reg [31:0] C;
    wire [63:0] P;
    
    madd32 DUT (clk, ce, sclr,   
                A, B, C,
                P);
   
    reg [63:0] result_gold;
   
   always #5 clk = ~clk; 
            
   initial begin
    #0 clk = 0; ce=0; sclr=1;
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1; A = 32'h1234_1746; B = 32'hBCAF_6005; C = 32'h0;
    result_gold = A*B + C;
    #10 A = 32'h4567_1746; B = 32'hAF60_0598; C = 32'hABCD_7468;
    result_gold = A*B + C;
    #10 A = 32'hCD34_1746; B = 32'hFE29_E427; C = 32'hA1f3_41cB;
    result_gold = A*B + C;
    #100 $finish;
   end

endmodule
