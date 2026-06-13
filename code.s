.macro enter size
	stmg	%r6, %r15, 48(%r15)
	lay	%r15, -(160+\size)(%r15)
.endm

.macro leave size
	lay	%r15, (160+\size)(%r15)
	lmg	%r6, %r15, 48(%r15)
.endm

.macro ret
	br	%r14
.endm

.macro call func
	brasl	%r14, \func
.endm

.macro	read_char
	enter	8
	larl	%r2, rcf
	lay	%r3, 167(%r15)
	call	scanf
	lb	%r2, 167(%r15)
	leave	8
.endm

.macro print_char
	enter	0
	larl	%r2, pcf
	call	printf
	leave	0
.endm

.macro print_long	
	enter	0
	larl	%r2, pif
	call	printf
	leave	0
.endm

.data
.align 8
rcf:	.asciz	"%c"
.align 8
pcf:	.asciz	"%c"
.align 8
pif:	.asciz "%ld"
.align 8

input:		.space 200
input_two: 	.space 200
operator:	.space 10
add:		.space 200
sub:		.space 200
mul:		.space 200
temp_mul:	.space 200

.text
.global main

main:
	enter	0
start_get:
	larl	%r6, input
	lgfi 	%r7, 0		# lenght of input one
get_input:
	read_char
	cfi	%r2, '\n'		
	je	get_input_two
	cfi %r2, 'q'
	je End
			
	stc	%r2, 0(%r6)		
	agfi	%r6, 1	
	agfi	%r7, 1		
	j	get_input

get_input_two:

	larl %r10, operator
get_operator:
	read_char
	cfi %r2, '\n'
	je get_input_three
	stc %r2, 0(%r10)
	j get_operator
get_input_three:
	larl %r8, input_two
	lgfi %r9, 0		# lenght of input two
getting:

	read_char
	cfi %r2, '\n'
	je operator_check
	
	stc %r2, 0(%r8)
	agfi %r8, 1
	agfi %r9, 1
	j getting
	
operator_check:

	lgb %r4, 0(%r10)
	
	cfi %r4, '+'
	je add_128
	
	cfi %r4, '-'
	je sub_128
	
	cfi %r4, '*'
	je mul_128
	
add_128:

	larl %r10, input
	agfr %r10, %r7
	agfi %r10, -1
	
	larl %r11, input_two
	agfr %r11, %r9
	agfi %r11, -1
	
	larl %r14, add
	lgfi %r12, 0		# first
	lgfi %r13, 0		# second
	lgr %r6, 0
	

calc_add:
	
	clgr %r7, %r12
	je print_output_add
	
	lgb %r4, 0(%r11)
	agfi %r11, -1
	
	lgb %r5, 0(%r10)
	agfi %r10, -1
	
	agfi %r4, -48
	agfi %r5, -48
	
	agfr %r5, %r4
	agfr %r5, %r6
	
	lgfi %r6, 10
	
	dsgr %r4, %r6
	lgr %r6, %r5
	
	stc %r4, 0(%r14)
	
	agfi %r14, 1
	agfi %r3, 1
	
	agfi %r12, 1
	j calc_add
	

print_output_add:

	stc %r6, 0(%r14)

	larl %r8, add
	agfi %r8, -1
		
print_loop_add:
	
	clgr %r8, %r14
	je go_to_input
	lgb %r3, 0(%r14)
	print_long
	agfi %r14, -1
	j print_loop_add
	

sub_128:
	
	
	larl %r10, input
	agfr %r10, %r7
	agfi %r10, -1
	
	larl %r11, input_two
	agfr %r11, %r9
	agfi %r11, -1
	
	larl %r14, sub
	
	lgfi %r12, 0		# first
	lgfi %r13, 0		# second
	lgr %r6, 0
	lgr %r8, 0
	
calc_sub:

	clgr %r7, %r12
	je print_output_sub
	
	lgb %r5, 0(%r10)
	agfi %r10, -1
	
	lgb %r4, 0(%r11)
	agfi %r11, -1
	
	agfi %r4, -48
	agfi %r5, -48
	
	sgfr %r5, %r4
	agfr %r5, %r6	
	
	cfi %r5, 0
	jl  condition_sub
	
	stc %r5, 0(%r14)
	
	lgfi %r6, 0
	agfi %r14, 1
	
	agfi %r12, 1
	j calc_sub
	
condition_sub:

	agfi %r5, 10
	lgfi %r6, -1
	
	stc	%r5, 0(%r14)
	
	agfi %r14, 1
	agfi %r12, 1
	j calc_sub
	
print_output_sub:
	
	lgfi %r8, 0
	agfi %r7, 1
printing_reverse_sub:
	clgr %r7, %r8
	je go_to_input
	lgb %r3, 0(%r14)
	print_long
	agfi %r14, -1
	agfi %r8, 1
	j printing_reverse_sub
	
mul_128:

	larl %r4, mul
	lgfi %r11, 0
	lgfi %r5, 0
	
zero_temp_mul:

	cfi %r5, 100
	je calc_mul
	stc %r11, 0(%r4)
	agfi %r4, 1
	agfi %r5, 1
	j zero_temp_mul
	
calc_mul:
	
	larl %r11, input
	agfr %r11, %r7
	
	
	
calc_mul_loop_one:
	
	agfi %r7, -1
	larl %r6, input_two
	agfr %r6, %r9
	agfi %r6, -1
	
	lgr %r10, %r9
	agfi %r10, -1
	agfi %r11, -1
	
	cfi %r7, -1
	je print_mul
	
calc_mul_loop_two:
	
	cfi %r10, -1
	je calc_mul_loop_one
	
	lgb %r12, 0(%r6)
	lgb %r13, 0(%r11)
	
	agfi %r12, -48
	agfi %r13, -48
	
	msgr %r13, %r12
	
	lgr %r14, %r7
	agfr %r14, %r10
	agfi %r14, 1
	
	larl %r8, mul
	agfr %r8, %r14
	lgb %r3, 0(%r8)
	
	agfr %r13, %r3
	
	lgr %r3, %r14
	
	lgfi %r14, 10
	
	dsgr %r12, %r14
	stc %r12, 0(%r8)
	
	agfi %r8, -1
	lgb %r14, 0(%r8)
	
	agfr %r13, %r14
	stc %r13, 0(%r8)
	
	agfi %r6, -1
	agfi %r10, -1
	j calc_mul_loop_two
	
	
	
	
print_mul:

	larl %r8, mul
	agfr %r9, %r9
	
	lgfi %r10, 0
	
print_mul_numbers:

	clgr %r9, %r10
	je go_to_input
	lgb %r3, 0(%r8)
	print_long
	agfi %r8, 1
	agfi %r10, 1
	j print_mul_numbers
	
go_to_input:
	
	lgfi %r3, '\n'
	print_char
	j start_get
	
End:
	
	leave	0
 	xgr	%r2, %r2
	ret
