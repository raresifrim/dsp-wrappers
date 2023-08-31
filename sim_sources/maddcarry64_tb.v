module maddcarry64_tb();

    reg clk, ce, sclr, ap_start;
    
    reg [63:0] A;
    reg [63:0] B;
    reg [63:0] C;
    reg [63:0] CARRY;
    wire [63:0] P;
    wire ap_done;
    
    maddcarry64  DUT (clk, ce, sclr,   
                      ap_start,
                      A, B, C,
                      P, ap_done);
   
    reg [63:0] result_gold;
   
   always #5 clk = ~clk; 
            
   initial begin
    #0 clk = 0; ce = 0; sclr = 1; ap_start = 0; result_gold = 0; CARRY = 0; 
    //wait 100ns for GSR(Global Set Reset) to be asserted -> this controls the system reset of the DSP in simulation
    #110 sclr = 0; ce = 1;
    #20 ap_start = 1; A = 64'hF2AB_C746_12AB_C746; B = 64'hF0AF_6005_10AF_6005; C = 64'h0;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 64'hF41A_B746_341A_B746; B = 64'hCADF_9879_CADF_A99B;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 64'hA3B4_1746_A3B4_1746; B = 64'hD29F_E427_D29F_E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 64'hA3B4_1746_A3B4_1746; B = 64'hD29F_E427_D29F_E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 ap_start = 0; CARRY = 0;
    #20 ap_start = 1; A = 64'hA3D4_1746_A3D4_1746; B = 64'hF2AF_6005_12AF_6005; C = 64'h9657_EFFD_FDEF_FFFE;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 64'hFA41_B746_3A41_B746; B = 64'hCADF_9879_CADF_A99B;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 64'hF34A_1746_B34A_1746; B = 64'hE29F_E427_E29F_E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 A = 64'hF34A_1746_B34A_1746; B = 64'hE29F_E427_E29F_E427;
    {CARRY, result_gold} = A*B + C + CARRY;
    #10 ap_start = 0;
    #250 $finish;
   end

endmodule
