.data
	costante_dieci:
		.long 10
	costante_meno_uno:
		.long -1
	flag_di_controllo:
		.long 0
	contatore_zero:
		.long 0
	zeri_iniziali:
		.long 0
	flag_negativo:
		.long 0
	elementi_in_stack:
		.long 0
	
.text
	.global postfix

postfix:
	pushl %ebp
	movl %esp,%ebp
	pushl %eax
	pushl %ebx
	pushl %ecx
	pushl %edx
	pushl %esi		
	pushl %edi		#estraggo il puntatore della string output
	movl 12(%ebp),%edi	#porto il puntatore su edi		
	movl 8(%ebp),%esi	#metto il puntatore su esi
	xorl %eax,%eax	#metto 0 su eax
	xorl %ebx,%ebx	#metto 0 su ebx
	xorl %ecx,%ecx	#metto 0 su ecx
	xorl %edx,%edx	#metto 0 su edx
inizio:
	movb (%ecx,%esi),%bl
	cmp $47,%bl
		jg controlla_numeri
	cmp $43,%bl		#addizione
		je addizione
	cmp $45,%bl		#sottrazione
		je caso_meno
	cmp $42,%bl		#moltiplicazione
		je moltiplicazione
	cmp $47,%bl		#divisione
		je divisione
	cmp $32,%bl		#spazio
		je spazio
	cmp $0,%bl		#fine stringa ossia ’\0’
		je fine
	jmp fallimento

	
controlla_numeri:
	cmp $58,%bl
	jl caso_numeri
	jmp fallimento


caso_meno:
	movb $1,flag_di_controllo		
	inc %ecx
	jmp inizio

caso_numeri:
	cmp $1,flag_di_controllo		#se flag è attiva
	jne operazione_normale
	movb $2,flag_di_controllo				

operazione_normale:
	mull costante_dieci	#aggiungi cifra
	subb $48,%bl		#trasforma l’ultima cifra attraverso ascii		
	addl %ebx,%eax	#aggiungi dl a eax
	inc %ecx		#incremento ecx
	cmp $2,flag_di_controllo		#controllo se la sentinella del numero negativo è già accesa
	je inizio		#se sono uguali salto ad inizio
	movb $3,flag_di_controllo		#se non lo sono metto 3 su bl per segnalare che sto usando un num
	jmp inizio		#salto incondizionato ad inizio

spazio:
	cmp $1,flag_di_controllo
	je sottrazione
	cmp $2,flag_di_controllo
	jne nulla
	imull costante_meno_uno
	pushl %eax
	addl $1,elementi_in_stack
	inc %ecx
	xorl %eax,%eax
	xorl %edx,%edx
	xorb %bl,%bl
	movl $4,flag_di_controllo
	jmp inizio

nulla: 
	cmp $3,flag_di_controllo
	jne proprio_nulla
	pushl %eax
	addl $1,elementi_in_stack
	xorl %eax,%eax
	xorb %bl,%bl
	movl $4,flag_di_controllo

proprio_nulla:
	inc %ecx
	jmp inizio

		
addizione:
	popl %edx
	popl %eax
	addl %edx,%eax
	xorl %edx,%edx
	pushl %eax
	xorl %eax,%eax
	inc %ecx
	movl $4,flag_di_controllo
	subl $1,elementi_in_stack
	jmp inizio
	
moltiplicazione:
	popl %eax
	popl %edx
	imul %edx	
	pushl %eax
	xorl %eax,%eax
	xorl %edx,%edx
	inc %ecx
	movl $4,flag_di_controllo
	subl $1,elementi_in_stack
	jmp inizio

divisione:
	xorl %edx,%edx
	popl %ebx
	popl %eax
	idivl %ebx
	pushl %eax
	xorl %eax,%eax
	xorl %ebx,%ebx
	xorl %edx,%edx
	inc %ecx
	movl $4,flag_di_controllo
	subl $1,elementi_in_stack
	jmp inizio
	
sottrazione:
	popl %edx
	popl %eax
	subl %edx,%eax
	xorl %edx,%edx
	pushl %eax
	xorl %eax,%eax
	inc %ecx
	movl $4,flag_di_controllo
	subl $1,elementi_in_stack
	jmp inizio 

# I-73, n-110, v-118 , a-97 , l-108 , i-105 , d-100

fallimento:
	cmp $0,elementi_in_stack
	jg pulisci_stack
	xorl %ebx,%ebx
	movb $73,(%edi,%ebx)
	inc %ebx
	movb $110,(%edi,%ebx)
	inc %ebx
	movb $118,(%edi,%ebx)
	inc %ebx
	movb $97,(%edi,%ebx)
	inc %ebx
	movb $108,(%edi,%ebx)
	inc %ebx
	movb $105,(%edi,%ebx)
	inc %ebx
	movb $100,(%edi,%ebx)
	inc %ebx
	movb $0,(%edi,%ebx)

	xorl %ebx,%ebx
	xorl %eax,%eax
	jmp operazioni_finali

pulisci_stack:
	popl %eax
	subl $1,elementi_in_stack
	cmp $0,elementi_in_stack
	jg pulisci_stack
	jmp fallimento
		
fine:
	cmp $1,flag_di_controllo
	jne operazioni_finite
	popl %eax
	popl %edx
	subl %eax,%edx
	pushl %edx
	xorl %eax,%eax
	xorl %edx,%edx
operazioni_finite:
	popl %eax
	xorl %edx,%edx
	xorl %ecx,%ecx
	cmp $0,%eax
	jl numero_negativo
	jmp cicla

numero_negativo:
	imull costante_meno_uno
	movl $1,flag_negativo
	xorl %edx,%edx
	jmp cicla

cicla:
	divl costante_dieci
	cmp $0,%dl
		je controllo_zeri
		jne controllo_flag
		
controllo_flag:
	cmp $0,zeri_iniziali
	jne riprendi
	movl $1,zeri_iniziali
	jmp riprendi

controllo_zeri:
	cmp $0,zeri_iniziali
	jne riprendi
	addl $1,contatore_zero
	movl contatore_zero,%ebx
	xorl %ebx,%ebx
	jmp riprendi

riprendi:
	addl $48,%edx
	movb %dl,(%edi,%ecx)
	inc %ecx
	xorl %edx,%edx
	cmp $0,%eax
	jg cicla
	movb $0,(%edi,%ecx)
	xorl %eax,%eax
	xorl %ecx,%ecx
	xorl %edx,%edx

rileggi:
	movb (%edi,%ecx),%bl
	cmp $47,%bl
		jg aggiungi
	jmp ultima_lettura


aggiungi:
	mull costante_dieci
	subb $48,%bl
	addl %ebx,%eax
	xorl %ebx,%ebx
	inc %ecx
	jmp rileggi

ultima_lettura:
	xorl %edx,%edx
	xorl %ecx,%ecx
	cmp $0,%eax
	jne non_zero
	jmp zeri_finali

non_zero:
	cmp $1,flag_negativo
	jne cicla1
	movb $45,(%edi,%ecx)
	inc %ecx
	jmp cicla1

cicla1:
	divl costante_dieci
	addl $48,%edx
	movb %dl,(%edi,%ecx)
	inc %ecx
	xorl %edx,%edx
	cmp $0,%eax
	jg cicla1
	cmp $0,contatore_zero
	jg zeri_finali
	jmp ultime_operazioni

zeri_finali:
	movb $48,(%edi,%ecx)
	inc %ecx
	subl $1,contatore_zero
	cmp $0,contatore_zero
	jg zeri_finali
	movb $0,(%edi,%ecx)
	jmp ultime_operazioni

ultime_operazioni:
	movb $0,(%edi,%ecx)

operazioni_finali:
	popl %edi
	popl %esi
	popl %edx
	popl %ecx
	popl %ebx
	popl %eax
	popl %ebp
	ret
	




