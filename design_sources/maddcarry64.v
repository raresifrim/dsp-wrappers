//Multiply and Add With Carry Accumulate (MADD+CARRY)
//this module performs the multiply and add operation (MADD -> A*B + C) 
//followed by another addition of the accumulated carry from the previous operation -> {NEW_CARRY, S} = A*B + C + PREV_CARRY
//implemented using only DSPs and delay registers (FFs, SRLs); uses only a LUT2 for a bool gate that controls when to load the next carry
//operates on 64bit words  
module maddcarry64(input clk,
                   input ce,
                   input sclr,
                   input ap_start,
                   input  [63:0] A,
                   input  [63:0] B,
                   input  [63:0] C,
                   output [63:0] P,
                   output ap_done);
    
    wire [127:0] S; //PCARRY represents P + accumulated carry
    reg  [63:0] CARRY_REG;
    
    wire start_carry;
    wire Q;
    
    //we need the SRL32 primitive as we have to wait for 20(>16) cycles
    SRLC32E #(
      .INIT(32'h00000000) // Initial Value of Shift Register
    ) SRLC32E_inst (
      .Q(Q),     // SRL data output
      .Q31(), // SRL cascade output pin
      .A(5'b10010),     // 5-bit shift depth select input
      .CE(ce),   // Clock enable input
      .CLK(clk), // Clock input
      .D(ap_start)      // SRL data input
    );

    FDRE FDRE_inst (
        .Q(start_carry),   // 1-bit output: Data
        .C(clk),   // 1-bit input: Clock
        .CE(ce), // 1-bit input: Clock enable
        .D(Q),   // 1-bit input: Data
        .R(1'b0)    // 1-bit input: Synchronous reset
    );
    
    //this uses the SRL16 primitive               
    delay_line#(.WIDTH(1),.LENGTH(3)) delayDone(
                   clk, ce,
                   start_carry,
                   ap_done);
    
 
    //the Multiply and Add module
    madd64 madd64_inst(clk, ce, sclr,
                       A, B, C,
                       S);    
  
   
    //ap_start must be maintained high for a series of inputs
    //for which we want to accumulate the carry and add it at the next iteration
    //once ap_start becomes low, the carry eccumulator is reset and prepared for next batch
    always@(posedge clk) begin
        if(sclr || ~start_carry)
            CARRY_REG <= 0;
        else if(ce)
            CARRY_REG <= S[127:64];
    end
    
    wire [15:0] CARRY_REG_high;
    //we need to delay the MSB for the adder               
    delay_line#(.WIDTH(16),.LENGTH(1)) delayCARRY(
                   clk, ce,
                   CARRY_REG[63:48],
                   CARRY_REG_high);
  
    
    wire [3:0] DSP_CARRY;
    wire [47:0] DSP_POUT1, DSP_POUT2; 
    wire [63:0] P_delayed;
    
    delay_line#(.WIDTH(64),.LENGTH(1)) delayP(
                   clk, ce,
                   {DSP_POUT2[15:0], DSP_POUT1},
                   P_delayed);
  
    assign P = P_delayed;
    
       DSP48E2 #(
      // Feature Control Attributes: Data Path Selection
      .USE_MULT("NONE"),             // Select multiplier usage (DYNAMIC, MULTIPLY, NONE)
      // Register Control Attributes: Pipeline Register Configuration
      .ACASCREG(1),                      // Number of pipeline stages between A/ACIN and ACOUT (0-2)
      .ADREG(0),                         // Pipeline stages for pre-adder (0-1)
      .ALUMODEREG(0),                    // Pipeline stages for ALUMODE (0-1)
      .AREG(1),                          // Pipeline stages for A (0-2)
      .BCASCREG(1),                      // Number of pipeline stages between B/BCIN and BCOUT (0-2)
      .BREG(1),                          // Pipeline stages for B (0-2)
      .CARRYINREG(0),                    // Pipeline stages for CARRYIN (0-1)
      .CARRYINSELREG(0),                 // Pipeline stages for CARRYINSEL (0-1)
      .CREG(1),                          // Pipeline stages for C (0-1)
      .DREG(0),                          // Pipeline stages for D (0-1)
      .INMODEREG(0),                     // Pipeline stages for INMODE (0-1)
      .MREG(0),                          // Multiplier pipeline stages (0-1)
      .OPMODEREG(1),                     // Pipeline stages for OPMODE (0-1)
      .PREG(1)                           // Number of pipeline stages for P (0-1)
   )
   DSP48E2_inst (
      // Cascade outputs: Cascade Ports
      .ACOUT(),                   // 30-bit output: A port cascade
      .BCOUT(),                   // 18-bit output: B cascade
      .CARRYCASCOUT(),     // 1-bit output: Cascade carry
      .MULTSIGNOUT(),       // 1-bit output: Multiplier sign cascade
      .PCOUT(),                   // 48-bit output: Cascade output
      // Control outputs: Control Inputs/Status Bits
      .OVERFLOW(),             // 1-bit output: Overflow in add/acc
      .PATTERNBDETECT(), // 1-bit output: Pattern bar detect
      .PATTERNDETECT(),   // 1-bit output: Pattern detect
      .UNDERFLOW(),           // 1-bit output: Underflow in add/acc
      // Data outputs: Data Ports
      .CARRYOUT(DSP_CARRY),             // 4-bit output: Carry
      .P(DSP_POUT1),                           // 48-bit output: Primary data
      .XOROUT(),                 // 8-bit output: XOR data
      // Cascade inputs: Cascade Ports
      .ACIN(30'b0),                     // 30-bit input: A cascade data
      .BCIN(18'b0),                     // 18-bit input: B cascade
      .CARRYCASCIN(1'b0),       // 1-bit input: Cascade carry
      .MULTSIGNIN(1'b0),         // 1-bit input: Multiplier sign cascade
      .PCIN(48'b0),                     // 48-bit input: P cascade
      // Control inputs: Control Inputs/Status Bits
      .ALUMODE(4'b0000),               // 4-bit input: ALU control
      .CARRYINSEL(3'b000),         // 3-bit input: Carry select
      .CLK(clk),                       // 1-bit input: Clock
      .INMODE(5'b0),                 // 5-bit input: INMODE control
      .OPMODE(9'b000110011),                 // 9-bit input: Operation mode
      // Data inputs: Data Ports
      .A(S[47:18]),                           // 30-bit input: A data
      .B(S[17:0]),                           // 18-bit input: B data
      .C(CARRY_REG[47:0]),                           // 48-bit input: C data
      .CARRYIN(DSP_POUT2[16]),               // 1-bit input: Carry-in
      .D(27'b0),                           // 27-bit input: D data
      // Reset/Clock Enable inputs: Reset/Clock Enable Inputs
      .CEA1(1'b0),                     // 1-bit input: Clock enable for 1st stage AREG
      .CEA2(ce),                     // 1-bit input: Clock enable for 2nd stage AREG
      .CEAD(1'b0),                     // 1-bit input: Clock enable for ADREG
      .CEALUMODE(1'b0),           // 1-bit input: Clock enable for ALUMODE
      .CEB1(1'b0),                     // 1-bit input: Clock enable for 1st stage BREG
      .CEB2(ce),                     // 1-bit input: Clock enable for 2nd stage BREG
      .CEC(ce),                       // 1-bit input: Clock enable for CREG
      .CECARRYIN(1'b0),           // 1-bit input: Clock enable for CARRYINREG
      .CECTRL(ce),                 // 1-bit input: Clock enable for OPMODEREG and CARRYINSELREG
      .CED(1'b0),                       // 1-bit input: Clock enable for DREG
      .CEINMODE(1'b0),             // 1-bit input: Clock enable for INMODEREG
      .CEM(1'b0),                       // 1-bit input: Clock enable for MREG
      .CEP(ce),                       // 1-bit input: Clock enable for PREG
      .RSTA(sclr),                     // 1-bit input: Reset for AREG
      .RSTALLCARRYIN(1'b0),   // 1-bit input: Reset for CARRYINREG
      .RSTALUMODE(1'b0),         // 1-bit input: Reset for ALUMODEREG
      .RSTB(sclr),                     // 1-bit input: Reset for BREG
      .RSTC(sclr),                     // 1-bit input: Reset for CREG
      .RSTCTRL(sclr),               // 1-bit input: Reset for OPMODEREG and CARRYINSELREG
      .RSTD(1'b0),                     // 1-bit input: Reset for DREG and ADREG
      .RSTINMODE(1'b0),           // 1-bit input: Reset for INMODEREG
      .RSTM(1'b0),                     // 1-bit input: Reset for MREG
      .RSTP(sclr)                      // 1-bit input: Reset for PREG
   );
    
    DSP48E2 #(
      // Feature Control Attributes: Data Path Selection
      .USE_MULT("NONE"),             // Select multiplier usage (DYNAMIC, MULTIPLY, NONE)
      // Register Control Attributes: Pipeline Register Configuration
      .ACASCREG(1),                      // Number of pipeline stages between A/ACIN and ACOUT (0-2)
      .ADREG(0),                         // Pipeline stages for pre-adder (0-1)
      .ALUMODEREG(0),                    // Pipeline stages for ALUMODE (0-1)
      .AREG(2),                          // Pipeline stages for A (0-2)
      .BCASCREG(1),                      // Number of pipeline stages between B/BCIN and BCOUT (0-2)
      .BREG(2),                          // Pipeline stages for B (0-2)
      .CARRYINREG(0),                    // Pipeline stages for CARRYIN (0-1)
      .CARRYINSELREG(0),                 // Pipeline stages for CARRYINSEL (0-1)
      .CREG(1),                          // Pipeline stages for C (0-1)
      .DREG(0),                          // Pipeline stages for D (0-1)
      .INMODEREG(0),                     // Pipeline stages for INMODE (0-1)
      .MREG(0),                          // Multiplier pipeline stages (0-1)
      .OPMODEREG(1),                     // Pipeline stages for OPMODE (0-1)
      .PREG(0)                           // Number of pipeline stages for P (0-1)
   )
   DSP48E2_inst2 (
      // Cascade outputs: Cascade Ports
      .ACOUT(),                   // 30-bit output: A port cascade
      .BCOUT(),                   // 18-bit output: B cascade
      .CARRYCASCOUT(),     // 1-bit output: Cascade carry
      .MULTSIGNOUT(),       // 1-bit output: Multiplier sign cascade
      .PCOUT(),                   // 48-bit output: Cascade output
      // Control outputs: Control Inputs/Status Bits
      .OVERFLOW(),             // 1-bit output: Overflow in add/acc
      .PATTERNBDETECT(), // 1-bit output: Pattern bar detect
      .PATTERNDETECT(),   // 1-bit output: Pattern detect
      .UNDERFLOW(),           // 1-bit output: Underflow in add/acc
      // Data outputs: Data Ports
      .CARRYOUT(),             // 4-bit output: Carry
      .P(DSP_POUT2),                           // 48-bit output: Primary data
      .XOROUT(),                 // 8-bit output: XOR data
      // Cascade inputs: Cascade Ports
      .ACIN(30'b0),                     // 30-bit input: A cascade data
      .BCIN(18'b0),                     // 18-bit input: B cascade
      .CARRYCASCIN(),       // 1-bit input: Cascade carry
      .MULTSIGNIN(1'b0),         // 1-bit input: Multiplier sign cascade
      .PCIN(48'b0),                     // 48-bit input: P cascade
      // Control inputs: Control Inputs/Status Bits
      .ALUMODE(4'b0000),               // 4-bit input: ALU control
      .CARRYINSEL(3'b000),         // 3-bit input: Carry select
      .CLK(clk),                       // 1-bit input: Clock
      .INMODE(5'b0),                 // 5-bit input: INMODE control
      .OPMODE(9'b000110011),                 // 9-bit input: Operation mode
      // Data inputs: Data Ports
      .A(30'b0),                           // 30-bit input: A data
      .B({2'b0, S[63:48]}),                           // 18-bit input: B data
      .C({32'b0, CARRY_REG_high}),                           // 48-bit input: C data
      .CARRYIN(DSP_CARRY[3]),               // 1-bit input: Carry-in
      .D(27'b0),                           // 27-bit input: D data
      // Reset/Clock Enable inputs: Reset/Clock Enable Inputs
      .CEA1(ce),                     // 1-bit input: Clock enable for 1st stage AREG
      .CEA2(ce),                     // 1-bit input: Clock enable for 2nd stage AREG
      .CEAD(1'b0),                     // 1-bit input: Clock enable for ADREG
      .CEALUMODE(1'b0),           // 1-bit input: Clock enable for ALUMODE
      .CEB1(ce),                     // 1-bit input: Clock enable for 1st stage BREG
      .CEB2(ce),                     // 1-bit input: Clock enable for 2nd stage BREG
      .CEC(ce),                       // 1-bit input: Clock enable for CREG
      .CECARRYIN(1'b0),           // 1-bit input: Clock enable for CARRYINREG
      .CECTRL(ce),                 // 1-bit input: Clock enable for OPMODEREG and CARRYINSELREG
      .CED(1'b0),                       // 1-bit input: Clock enable for DREG
      .CEINMODE(1'b0),             // 1-bit input: Clock enable for INMODEREG
      .CEM(1'b0),                       // 1-bit input: Clock enable for MREG
      .CEP(1'b0),                       // 1-bit input: Clock enable for PREG
      .RSTA(sclr),                     // 1-bit input: Reset for AREG
      .RSTALLCARRYIN(1'b0),   // 1-bit input: Reset for CARRYINREG
      .RSTALUMODE(1'b0),         // 1-bit input: Reset for ALUMODEREG
      .RSTB(sclr),                     // 1-bit input: Reset for BREG
      .RSTC(sclr),                     // 1-bit input: Reset for CREG
      .RSTCTRL(sclr),               // 1-bit input: Reset for OPMODEREG and CARRYINSELREG
      .RSTD(1'b0),                     // 1-bit input: Reset for DREG and ADREG
      .RSTINMODE(1'b0),           // 1-bit input: Reset for INMODEREG
      .RSTM(1'b0),                     // 1-bit input: Reset for MREG
      .RSTP(1'b0)                      // 1-bit input: Reset for PREG
   );

    
endmodule     
    