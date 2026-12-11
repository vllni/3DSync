#include "pathutil.h"

#include <ctype.h>

const char *TEMP_SUFFIX = ".3dstmp";
const char *BACKUP_SUFFIX = ".3dsbak";

std::string normalizeRemotePath(const std::string &path, bool leadingSlash)
{
    std::string out;
    for (size_t i = 0; i < path.size(); i++)
    {
        char c = (path[i] == '\\') ? '/' : path[i];
        // Drop a leading separator and collapse runs of them.
        if (c == '/' && (out.empty() || out[out.size() - 1] == '/'))
            continue;
        out += c;
    }
    while (!out.empty() && out[out.size() - 1] == '/')
        out.erase(out.size() - 1);

    if (leadingSlash && !out.empty())
        out = "/" + out;
    return out;
}

static bool hasSuffix(const std::string &path, const char *suffix)
{
    size_t suffixLen = 0;
    while (suffix[suffixLen] != '\0')
        suffixLen++;
    return path.size() > suffixLen &&
           path.compare(path.size() - suffixLen, suffixLen, suffix) == 0;
}

bool isTempTransferName(const std::string &path)
{
    return hasSuffix(path, TEMP_SUFFIX);
}

bool isTransferLeftover(const std::string &path)
{
    return hasSuffix(path, TEMP_SUFFIX) || hasSuffix(path, BACKUP_SUFFIX);
}

bool isSafeRelativePath(const std::string &relPath)
{
    if (relPath.size() < 2 || relPath[0] != '/')
        return false;
    size_t start = 1;
    while (start <= relPath.size())
    {
        size_t end = relPath.find('/', start);
        if (end == std::string::npos)
            end = relPath.size();
        std::string segment = relPath.substr(start, end - start);
        if (segment.empty() || segment == "." || segment == "..")
            return false;
        start = end + 1;
    }
    for (char c : relPath)
        if (c == '\\' || (unsigned char)c < 0x20 || c == 0x7f)
            return false;
    return true;
}

std::string asciiLower(const std::string &s)
{
    std::string out(s);
    for (char &c : out)
        c = (char)tolower((unsigned char)c);
    return out;
}
