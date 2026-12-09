import { withBasePath } from '@/lib/base-path';
import { cn } from '@/lib/cn';

export function Logo({ className }: { className?: string }) {
  return (
    // eslint-disable-next-line @next/next/no-img-element
    <img
      src={withBasePath('/huzf-login-logo.png')}
      alt="huzf"
      className={cn('w-auto object-contain', className)}
    />
  );
}
