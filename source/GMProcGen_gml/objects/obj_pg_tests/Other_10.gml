pg_page_check("self-test page", passed == array_length(results), $"{passed} of {array_length(results)}");
pg_say($"{passed} of {array_length(results)} passed");
