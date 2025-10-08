Wait-Debugger
# Regular Expressions basics:

#region Matching file names and file content

# Search using regular expressions in PowerShell
Get-ChildItem -Path .\temp | Group-Object Extension
Get-ChildItem .\temp | Where-Object Name -Like '*.log'
Get-ChildItem .\temp | Where-Object Name -Match '.*\.log'

# Try this with the Like operator:
Get-ChildItem .\temp | Where-Object Name -Match '\d{4}.log'
Get-ChildItem .\temp | Where-Object Name -Match '-\d{4}.log'

# Anchors
# ^ = beginning of line
Get-ChildItem .\temp | Where-Object Name -Match '^a'

# $ = end of line
Get-ChildItem .\temp | Where-Object Name -Match 'e$'

# Using anchors in real life (\s will be explained later)
(Get-Content .\httpd.conf) -notmatch '^\s*#' -notmatch '^$'

# word characters
# \w = [a-zA-Z0-9_]
(Get-Content .\httpd.conf) -match '^\w'

# non-word characters
# \W = [^a-zA-Z0-9_]
(Get-Content .\httpd.conf) -match '^\W'

# digit characters
# \d = [0-9]
(Get-Content .\httpd.conf) -match '\d$'

# non-digit characters
# \D = [^0-9]
(Get-Content .\httpd.conf) -match '\D$'

# whitespace characters
# \s = [ \t\r\n]
(Get-Content .\httpd.conf) -match '^\s\w'
(Get-Content .\httpd.conf) -match '^\s\w' | Format-Hex

# non-whitespace characters
# \S = [^ \t\r\n]
(Get-Content .\httpd.conf) -match '^\S'

# \t = tab
# \r = carriage return
# \n = newline

# Quantifiers
# * = 0 or more
(Get-Content .\httpd.conf) -match '^\s*\w'

# + = 1 or more
(Get-Content .\httpd.conf) -match '^\s+\w'

# ? = 0 or 1
(Get-Content .\httpd.conf) -match '^<\/?\w'

# {n} = exactly n
(Get-Content .\httpd.conf) -match '^\s{1}\w'

# {n,} = n or more
(Get-Content .\httpd.conf) -match '^\s{2,}\w'

# {n,m} = between n and m
(Get-Content .\httpd.conf) -match '^\s{1,3}\w'

# | = or
(Get-Content .\httpd.conf) -match '^\s*(#|<)\w'

# () = grouping
(Get-Content .\httpd.conf) -match '^\s*(#|<)(\w+)'

# . = any character except newline
(Get-Content .\httpd.conf) -match '^<.*>'
(Get-Content .\httpd.conf) -match '^<.+>'

# \ = escape character
(Get-Content .\httpd.conf) -match '\(.+\)'
(Get-Content .\httpd.conf) -match '\\'
(Get-Content .\httpd.conf) -match '\\$'

# [] = character class
(Get-Content .\httpd.conf) -match '^[a-g]'

# [^] = negated character class
(Get-Content .\httpd.conf) -match '^[^aeiou#<\sl]'

# \b = word boundary
(Get-Content .\httpd.conf) -match '\bmod\b'
(Get-Content .\httpd.conf) -match 'mod'


# Important distinction about the -match operator:
# If you pass an array to the -match operator,
# like all the above examples using Get-Content,
# it returns the matching values

# However, the -match operator returns a boolean value (True or False)
# when you pass a single string to it
'team' -match 'i'
# It also populates the $matches automatic variable
'assume' -match 'me'
$matches
# But be careful with the $matches variable
'team' -match 'i'
$matches

#endregion Matching file names and file content

#region Parsing text to find what you want using regular expressions:

# How to select text in a file using regular expressions in PowerShell
Get-Content -Path .\PhoneNumbers.csv -TotalCount 10
(Get-Content .\PhoneNumbers.csv) -match 'smith'
# PowerShell is not case sensitive by default (unless it is...)
# https://www.youtube.com/watch?v=xhJQB6szWFE
# Linux and Mac are case sensitive by default
# This is important for commands like grep, sed, awk, and many tools that have search,
# like vi, more, less, etc.

# I like Select-String (alias sls) over the match operator because reasons
Get-Help Select-String -Online

# Matches any LastNames starting with the letter 'a'
Get-Content .\PhoneNumbers.csv | Select-String ',a'
Get-Content .\PhoneNumbers.csv | Select-String ',[abc]'    # Matches any LastNames starting with 'a', 'b', or 'c'
Get-Content .\PhoneNumbers.csv | Select-String ',[a-c]'    # Matches any lowercase letter 'a' through 'c'
Compare-Object (Get-Content .\PhoneNumbers.csv | Select-String ',[abc]') (Get-Content .\PhoneNumbers.csv | Select-String ',[a-c]')
Compare-Object (Get-Content .\PhoneNumbers.csv | Select-String ',[abc]') (Get-Content .\PhoneNumbers.csv | Select-String ',[a-c]') -IncludeEqual

Get-Content .\PhoneNumbers.csv | Select-String ',[^a-w]'   # Matches any LastNames not starting with 'a' through 'w'
# Yeah, fun, right? This is why you have to be careful with regex.
Get-Content .\PhoneNumbers.csv | Select-String ',[^a-w\d\(]'   # Matches any LastNames not starting with 'a', 'b', or 'c'

# Let's play with the phone numbers
Get-Content .\PhoneNumbers.csv | Select-String '(555)'
Get-Content .\PhoneNumbers.csv | Select-String '(555)' -SimpleMatch
Get-Content .\PhoneNumbers.csv | Select-String '\(555\)'   # Escape the parentheses

# Fixing the phone number mess
$regex = ',\D?(\d{3})\D?\D?(\d{3})\D?(\d{4})'
(Get-Content .\PhoneNumbers.csv | Select-Object -First 10) -match $regex
(Get-Content .\PhoneNumbers.csv | Select-Object -First 10) | Select-String $regex
(Get-Content .\PhoneNumbers.csv | Select-Object -First 10) -replace $regex, ',($1)$2-$3'

#endregion Parsing text to find what you want using regular expressions:

# Search and replace using regular expressions in VSCode
# Search:
# ^(\w+.*\S)(\s+)(#.*)$
# Replace:
# $3
# $1

# Using VS Code and regular expressions search and replace
# https://blog.stevenjudd.com/Advanced-Search-and-Replace-in-VSCode/
# https://code.visualstudio.com/docs/editor/codebasics#_search-and-replace

function Get-sjCommandHistorySearch {
  param (
    [string]$SearchText
  )
  Get-Content (Get-PSReadLineOption).HistorySavePath | Select-String -Pattern $SearchText
}

Get-sjCommandHistorySearch 'sls.*matches.*groups.*where' | more

# Parsing a syslog file using regular expressions in PowerShell
# https://gist.github.com/stevenjudd/34532d354a975075412e206a68c49e0c

# Steps to learning regular expressions
# 1. Learn the syntax
# 2. Practice, practice, practice
# 3. Use a regex tester
# This was from Copilot chat 😜

# Steven's List
# 1. Stop using the Like operator and start using -Match and -NotMatch
# 2. Use https://regex101.com/ to learn the systax and test your regex
# 3. Use an LLM of your choice to help you build your regex

# More info on Regular Expressions
# https://www.amazon.com/Modern-Automation-PowerShell-Michael-Zanatta/dp/B0BSC55Y8N

# Steven's Links
# https://blog.stevenjudd.com -- Knowledge
# https://ShortcutYour.life -- Content
# https://www.youtube.com/watch?v=_oFBZKzrHMg&list=PLbbdOEFLNWAOmGYmdttVHNS0dDYW0F_lt -- YouTube playlist
# https://store.stevenjudd.com -- Merch
# https://gift.stevenjudd.com -- Time, Talent, and Treasure
# https://value4value.info -- Philosophy

# Contact Steven
# X/Twitter: @stevenjudd
# BlueSky: @stevenjudd.bsky.social
# GitHub: https://github.com/stevenjudd
# LinkedIn: https://linkedin.com/in/stevenjudd