(* use_dsp = "yes" *)
module add32(input clk,
             input         CARRYIN,
             input  [31:0] CONCAT,
             input  [31:0] C,
             output [31:0] P,
             output        CARRYOUT);
             
   reg [31:0] RCONCAT, RC;
   //reg RCARRYIN;
   reg [31:0] PL;
   reg RCARRYOUT;
    
    //behaviour of one DSP that produce a 32bit+32bit addition
   //here we can infer the DSP instead of instantiating it as Vivado understands what we want and produces the desired circuit
   //we need two cycles in total (one for inputs, one for output) for max frequency of the DSP
   //but we bypass the carry in register and connect it directly(CARRYINREG=0) so that it only takes only one extra cycle to recalculate the output
    always@(posedge clk) begin
        //first pipeline level
        RCONCAT  <= CONCAT;
        RC       <= C;
        //RCARRYIN <= CARRYIN;
        //second pipeline level
        {RCARRYOUT, PL} <= RCONCAT + RC + CARRYIN;
    end      

    assign {CARRYOUT, P} = {RCARRYOUT, PL};  
    
endmodule
