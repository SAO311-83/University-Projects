#define N 25
int ef_b = (BUF_SIZE / N);
long int Mean_Array[N];

int start_mean_x1 = 35;
int end_mean_x1 = 285;
int start_mean_y1 = 20;
int end_mean_y1 = 80;
int mean_an = 250;

void Plot_Audio()
{
	long int max_place_holder = 0;
	int i = 0;
	int j = 0;
	int z = 0;
	int scale = 50;
	double start_time = 0;
	double Finish_time = 0;

	alt_timestamp_start();
	start_time = alt_timestamp();
	for (i = 0; i < N; i = i + 1)
	{
		Mean_Array[i] = 0;
	}

	for (i = 0; i < BUF_SIZE; i = i + 1){
		Mean_Array[(i / ef_b)] += r_buf[i];
	}

	for (i = 0; i < N; i = i + 1){
		Mean_Array[i] = (Mean_Array[i] / ef_b);
		if (Mean_Array[i] > max_place_holder){
			max_place_holder = Mean_Array[i];
		}
	}

	for (i = 0; i < N; i = i + 1){
		Mean_Array[i] = (Mean_Array[i] * scale);
		Mean_Array[i] = (Mean_Array[i] / max_place_holder);
	}

	for (i = 0; i < N; i = i + 1){
		VGA_box(((start_mean_x1 + ((250 / N) * i))+1), (60 - Mean_Array[i]),( ((start_mean_x1 + ((250 / N) * (i + 1))))-1), (60), 0xffff);
	}
	Finish_time = alt_timestamp();
	double frequency = alt_timestamp_freq();
	double time_spent = ((Finish_time - start_time) / frequency);

	printf("Total time = %f\n", time_spent);
}


void VGA_box(int x1, int y1, int x2, int y2, short pixel_color)
{
	int offset, row, col;
	volatile short *pixel_buffer = (short *)0x08000000; // VGA pixel buffer

	/* assume that the box coordinates are valid */
	for (row = y1; row <= y2; row++)
	{
		col = x1;
		while (col <= x2)
		{
			offset = (row << 9) + col;
			*(pixel_buffer + offset) = pixel_color; // compute halfword address, set pixel
			++col;
		}
	}
}
