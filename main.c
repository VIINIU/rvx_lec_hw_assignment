// platform/lec_apb/app/test_mmio/src/main.c
#include "platform_info.h"
#include "ervp_printf.h"
#include "ervp_reg_util.h"

#define OFFSET_X 0x0
#define OFFSET_Y 0x4
#define OFFSET_Z 0x8
#define OFFSET_ADD 0xC
#define OFFSET_SUB 0xC
#define OFFSET_MAX 0x10
#define OFFSET_NOI_VALID 0x3

#define OFFSET_SIMD 0x14 
#define OFFSET_RELU 0x18
#define OFFSET_LEAKY_RELU 0x1C

static inline unsigned int get_test1_addr(unsigned int offset)
{
	return (I_TEST1_SLAVE_BASEADDR+offset);
}

void set_x(unsigned int value)
{
	REG32(get_test1_addr(OFFSET_X)) = value;
}

unsigned int get_x()
{
	return REG32(get_test1_addr(OFFSET_X));
}

void set_y(unsigned int value)
{
	REG32(get_test1_addr(OFFSET_Y)) = value;
}

unsigned int get_y()
{
	return REG32(get_test1_addr(OFFSET_Y));
}

void set_z(unsigned int value)
{
	REG32(get_test1_addr(OFFSET_Z)) = value;
}

unsigned int get_z()
{
	return REG32(get_test1_addr(OFFSET_Z));
}

void perform_add()
{
	REG32(get_test1_addr(OFFSET_ADD)) = 0;
}

void perform_sub()
{
	int temp;
	temp = REG32(get_test1_addr(OFFSET_SUB));
}

void perform_mac()
{
	REG32(get_test1_addr(OFFSET_MAX)) = 3;
}

void perform_simd1() {
    REG32(get_test1_addr(OFFSET_SIMD)) = 1;
}

int main() {    

	set_x(0x6745ABEF);
	printf("\nX: %x", get_x());
	set_y(0xABAB8967);
	printf("\nY: %x", get_y());
	perform_simd1();
	printf("\nZ: %x\n", get_z());
	return 0;
}


//void perform_relu() {
//    REG32(get_test1_addr(OFFSET_RELU)) = 1; 
//}
//void perform_leaky_relu() {
//    REG32(get_test1_addr(OFFSET_LEAKY_RELU)) = 1; 
//}
//int main() {    
    // Relu and Leaky ReLU test
	// set_x(0x7F8020FF); 
    // printf("\nInput Feature Map: %x\n", get_x());
    // perform_relu();
	// printf("ReLU Result: %x\n", get_z());
    // set_x(0x7F8020FF); 
    // printf("\nInput Feature Map: %x\n", get_x());
    // perform_leaky_relu();
	// printf("Leaky ReLU Result: %x\n", get_z());
//}
