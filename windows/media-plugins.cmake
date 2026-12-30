
# mumble-media: a static build only contains the Qt plugins that are linked in.
if(static)
	foreach(plugin DSServicePlugin WMFServicePlugin QWindowsAudioPlugin QGifPlugin QJpegPlugin QWebpPlugin)
		if(TARGET Qt5::${plugin})
			message(STATUS "mumble-media: linking ${plugin}")
			target_link_libraries(mumble_client_object_lib PUBLIC Qt5::${plugin})
		endif()
	endforeach()
endif()
