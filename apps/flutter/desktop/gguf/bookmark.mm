#import <Foundation/Foundation.h>
#include <string>

// This process serves one request. Keep its temporary file grant alive until
// process exit, including while transcribe.cpp has the weights mapped.
std::string resolveBookmark(const std::string& data) {
  @autoreleasepool {
    NSData* bookmark = [NSData dataWithBytes:data.data() length:data.size()];
    NSURL* url = [NSURL URLByResolvingBookmarkData:bookmark
                                           options:NSURLBookmarkResolutionWithoutUI
                                     relativeToURL:nil
                               bookmarkDataIsStale:nullptr
                                             error:nil];
    return url.isFileURL ? std::string(url.fileSystemRepresentation) : "";
  }
}
