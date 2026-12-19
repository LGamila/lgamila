import { Worker } from 'bullmq';
import redis from '@/lib/redis';
import { QueueName } from '@/types/queues';
import scheduleStreamCheck from './schedule-stream-check';
import streamCheck from './stream-check';

export const scheduleStreamCheckWorker = new Worker(
  QueueName.ScheduleStreamCheck,
  scheduleStreamCheck,
  {
    connection: redis,
    concurrency: 1,
    limiter: {
      max: 1,
      duration: 1000,
    },
  }
);

export const streamCheckWorker = new Worker(
  QueueName.StreamCheck,
  streamCheck,
  {
    connection: redis,
    concurrency: 10,
    limiter: {
      max: 10,
      duration: 1000,
    },
  }
);
