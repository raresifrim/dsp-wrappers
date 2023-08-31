module maddcarry24_tb();

    reg clk, ce, sclr, ap_start;
    
    reg [23:0] A;
    reg [23:0] B;
    reg [23:0] C;
    reg [23:0] CARRY;
    wire [23:0] P;
    wire ap_done;
    
    maddcarry24  DUT (clk, ce, sclr,   
                      ap_start,
                      A, B, C,
                      P, ap_done);
   
    reg [23:0] result_gold;
   
   always #5 clk = ~clk; 
            
   initial begin
    #0 clk = 0; ce = 0; sclr = 1; ap_start = 0; result_gold = 0; CARRY = 0; 
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1; ap_start = 1; A = 24'hABC746; B = 24'hAF6005; C = 24'h0;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 24'h341746; B = 24'hAF6005;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 24'h341746; B = 24'h29E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 ap_start = 0; CARRY = 0;
    #20 ap_start = 1; A = 24'h341746; B = 24'hAF6005; C = 24'h1234_5678;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 24'h341746; B = 24'hAF6005;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 24'h341746; B = 24'h29E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 ap_start = 0;
    #100 $finish;
   end

endmodule
