// cast-to-void.slang

// Regression test for the `(void)x` discard cast: the resulting `castToVoid`
// instruction used to be classified as side-effecting, so it survived DCE and
// reached code emit, where no backend had a case for it (SPIR-V aborted with
// "Unhandled local inst in spirv-emit: castToVoid"; the other targets reported
// an unexpected IR opcode).

//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK):-vk -compute
//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -compute
//TEST:SIMPLE(filecheck=SPIRV):-target spirv-asm -entry computeMain -stage compute

// CHECK: 0
// CHECK: 1
// CHECK: 2
// CHECK: 3

// SPIRV: OpEntryPoint

enum Color : int { Red = 1, Green = 2, Blue = 3 }

uniform Color c;

//TEST_INPUT:ubuffer(data=[0 0 0 0], stride=4):out,name=outputBuffer
RWStructuredBuffer<int> outputBuffer;

[numthreads(4, 1, 1)]
void computeMain(uint3 dispatchThreadID : SV_DispatchThreadID)
{
    uint tid = dispatchThreadID.x;

    int x = int(c) + int(tid);
    (void)x;

    outputBuffer[tid] = int(tid);
}
