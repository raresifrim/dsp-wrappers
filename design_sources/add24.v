
(* use_dsp = "yes" *)
module add24(input clk,
             input         CARRYIN,
             input  [23:0] CONCAT,
             input  [23:0] C,
             output [23:0] P,
             output        CARRYOUT);
             
   reg [23:0] RCONCAT, RC;
   //reg RCARRYIN;
   reg [23:0] PL;
   reg RCARRYOUT;
    
   //behaviour of one DSP that produce a 24+24 addition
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
