const projectBasePath = process.env.NEXT_PUBLIC_BASE_PATH?.replace(/\/$/, '') ?? '';

export function withBasePath(url: string, basePath = projectBasePath): string {
  if (
    !basePath ||
    !url.startsWith('/') ||
    url.startsWith('//') ||
    url.startsWith(`${basePath}/`) ||
    url === basePath
  ) {
    return url;
  }
  return `${basePath}${url}`;
}
