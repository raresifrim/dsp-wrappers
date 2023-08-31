module maddcarry32_tb();

    reg clk, ce, sclr, ap_start;
    
    reg [31:0] A;
    reg [31:0] B;
    reg [31:0] C;
    reg [31:0] CARRY;
    wire [31:0] P;
    wire ap_done;
    
    maddcarry32  DUT (clk, ce, sclr,   
                      ap_start,
                      A, B, C,
                      P, ap_done);
   
    reg [31:0] result_gold;
   
   always #5 clk = ~clk; 
            
   initial begin
    #0 clk = 0; ce = 0; sclr = 1; ap_start = 0; result_gold = 0; CARRY = 0; 
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1; ap_start = 1; A = 32'h12AB_C746; B = 32'h10AF_6005; C = 32'h0;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 32'h341A_B746; B = 32'hCADF_6005;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 32'hA3B4_1746; B = 32'hD29F_E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 ap_start = 0; CARRY = 0;
    #20 ap_start = 1; A = 32'hA3D4_1746; B = 32'h12AF_6005; C = 32'h1234_5678;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 32'h3A41_B746; B = 32'hDCAF_6005;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 32'hB34A_1746; B = 32'hE29F_E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 ap_start = 0;
    #100 $finish;
   end

endmodule
